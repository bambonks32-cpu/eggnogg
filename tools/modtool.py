#!/usr/bin/env python3
"""Validate and package Yule mods.

    python3 tools/modtool.py validate mods/yule_starter
    python3 tools/modtool.py package  mods/yule_starter   # -> dist/<id>-<version>.zip

Checks follow the manifest rules in docs/yule-api.md (section 3). This only
checks the package on disk; it cannot tell whether the mod works in the game.
"""
import argparse
import json
import re
import sys
import zipfile
from pathlib import Path

REQUIRED = {"id": 63, "name": 63, "version": 31, "author": 63, "entry": 127}
OPTIONAL_STR = {"description": 255, "config": 127, "storage": 127, "binds": 127}
LISTS = {"depends": 159, "optional_deps": 159, "conflicts": 63,
         "load_before": 63, "load_after": 63, "api_requires": 63}
KNOWN = set(REQUIRED) | set(OPTIONAL_STR) | set(LISTS) | {
    "api_version", "api_revision", "allow_api_mismatch", "priority"}
CONFIG_ROW = re.compile(
    r"^[A-Za-z0-9_.-]+\s*:\s*(bool|str|action|(int|float)(\[[^\]]*\])?|options\[[^\]]+\])\s*(,.*)?$")
# Player- or runtime-owned files that must not ship (docs: packaging checklist).
SKIP_NAMES = {"console_history.txt", "Thumbs.db", ".DS_Store"}
SKIP_SUFFIXES = {".log", ".tmp", ".bak"}


def no_duplicate_keys(pairs):
    seen = {}
    for key, value in pairs:
        if key in seen:
            raise ValueError(f"duplicate key {key!r}")
        seen[key] = value
    return seen


def validate(mod_dir: Path):
    errors, warnings = [], []
    manifest_path = mod_dir / "mod.json"
    if not manifest_path.is_file():
        return None, [f"{manifest_path} not found"], warnings
    try:
        manifest = json.loads(manifest_path.read_text(encoding="utf-8"),
                              object_pairs_hook=no_duplicate_keys)
    except ValueError as exc:
        return None, [f"mod.json is not strict JSON: {exc}"], warnings
    if not isinstance(manifest, dict):
        return None, ["mod.json must be a JSON object"], warnings

    for key, limit in REQUIRED.items():
        value = manifest.get(key)
        if not isinstance(value, str) or not value:
            errors.append(f"{key}: required non-empty string")
        elif len(value) > limit:
            errors.append(f"{key}: longer than {limit} characters")
    for key, limit in OPTIONAL_STR.items():
        if key in manifest:
            value = manifest[key]
            if not isinstance(value, str):
                errors.append(f"{key}: must be a string")
            elif len(value) > limit:
                errors.append(f"{key}: longer than {limit} characters")
    for key, limit in LISTS.items():
        if key in manifest:
            value = manifest[key]
            if not isinstance(value, list) or not all(isinstance(v, str) for v in value):
                errors.append(f"{key}: must be an array of strings")
            elif len(value) > 32:
                errors.append(f"{key}: more than 32 entries")
            elif any(len(v) > limit for v in value):
                errors.append(f"{key}: an entry is longer than {limit} characters")
    for key in ("api_version", "api_revision", "priority"):
        if key in manifest and (not isinstance(manifest[key], int) or isinstance(manifest[key], bool)):
            errors.append(f"{key}: must be an integer")
    if "allow_api_mismatch" in manifest:
        if not isinstance(manifest["allow_api_mismatch"], bool):
            errors.append("allow_api_mismatch: must be a boolean")
        elif manifest["allow_api_mismatch"]:
            warnings.append("allow_api_mismatch is true: do not release like this")
    if "api_version" not in manifest:
        warnings.append("api_version is not set (recommended: 1)")
    for key in sorted(set(manifest) - KNOWN):
        warnings.append(f"unknown manifest key {key!r}")

    mod_id = manifest.get("id")
    if isinstance(mod_id, str) and mod_id:
        if not re.fullmatch(r"[A-Za-z0-9_][A-Za-z0-9._-]{0,46}", mod_id):
            warnings.append("id is not content-compatible (<=47 chars, letters/digits/._-, "
                            "no leading dot or hyphen)")
        if mod_id != mod_id.lower():
            warnings.append("id should be lowercase")
    if mod_dir.name.startswith("_"):
        warnings.append("folder name starts with '_': the loader will ignore it")

    for key in ("entry", "config"):
        rel = manifest.get(key)
        if isinstance(rel, str) and rel:
            if Path(rel).is_absolute() or ".." in Path(rel).parts:
                errors.append(f"{key}: must be a path inside the mod folder")
            elif not (mod_dir / rel).is_file():
                errors.append(f"{key}: file {rel!r} not found")

    config_rel = manifest.get("config")
    if isinstance(config_rel, str) and (mod_dir / config_rel).is_file():
        lines = (mod_dir / config_rel).read_text(encoding="utf-8").splitlines()
        for number, line in enumerate(lines, 1):
            row = line.strip()
            if row and not row.startswith(("#", "//")) and not CONFIG_ROW.match(row):
                errors.append(f"{config_rel}:{number}: not a valid 'key: type, value' row")
    return manifest, errors, warnings


def packaged_files(mod_dir: Path, manifest: dict):
    skip = SKIP_NAMES | {manifest.get("storage", "storage.cfg"), manifest.get("binds", "binds.cfg")}
    for path in sorted(mod_dir.rglob("*")):
        rel = path.relative_to(mod_dir)
        if not path.is_file() or any(part.startswith(".") for part in rel.parts):
            continue
        if rel.as_posix() in skip or path.name in SKIP_NAMES or path.suffix in SKIP_SUFFIXES:
            continue
        yield path, rel


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("command", choices=["validate", "package"])
    parser.add_argument("mod_dir", type=Path)
    parser.add_argument("--out", type=Path, default=Path("dist"), help="output folder for package")
    args = parser.parse_args()

    manifest, errors, warnings = validate(args.mod_dir)
    for message in warnings:
        print(f"warning: {message}")
    for message in errors:
        print(f"error: {message}")
    if errors:
        return 1
    print(f"ok: {manifest['id']} {manifest['version']}")
    if args.command == "package":
        args.out.mkdir(parents=True, exist_ok=True)
        archive = args.out / f"{manifest['id']}-{manifest['version']}.zip"
        with zipfile.ZipFile(archive, "w", zipfile.ZIP_DEFLATED) as zf:
            for path, rel in packaged_files(args.mod_dir, manifest):
                zf.write(path, (Path(args.mod_dir.name) / rel).as_posix())
        with zipfile.ZipFile(archive) as zf:
            for name in zf.namelist():
                print(f"  {name}")
        print(f"wrote {archive}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
