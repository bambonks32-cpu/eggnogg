#!/usr/bin/env bash
# Build a local test install in .game/ (git-ignored):
#   1. download the free Windows build of EGGNOGG+ from madgarden's itch.io page;
#   2. add the Yule runtime from loaf's stable release channel, verifying every
#      file against the SHA-256 in the release manifest;
#   3. keep an untouched copy in .game/vanilla for comparison.
# Needs network access to madgarden.itch.io, itch.io's file host and loafiieee.com.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
OUT="${EGGNOGG_GAME_DIR:-$ROOT/.game}"
WORK="$OUT/download"
PAGE=https://madgarden.itch.io/eggnogg
CHANNEL=https://loafiieee.com/yule/releases/latest.json
mkdir -p "$WORK"

if [ ! -f "$WORK/eggnoggplus-win.zip" ]; then
  jar="$WORK/cookies.txt"; rm -f "$jar"
  curl -fsSL -m 60 -c "$jar" -o "$WORK/page.html" "$PAGE"
  csrf=$(grep -oE 'name="csrf_token" value="[^"]+"' "$WORK/page.html" | head -1 | sed 's/.*value="//;s/"$//')
  # The list of uploads (with ids) is on the download page, not the game page.
  curl -fsS -m 60 -b "$jar" -c "$jar" -X POST --data-urlencode "csrf_token=$csrf" \
    -H 'X-Requested-With: XMLHttpRequest' -o "$WORK/dl.json" "$PAGE/download_url"
  curl -fsSL -m 60 -b "$jar" -c "$jar" -o "$WORK/dlpage.html" \
    "$(python3 -c "import json,sys; print(json.load(open(sys.argv[1]))['url'])" "$WORK/dl.json")"
  upload=$(python3 - "$WORK/dlpage.html" <<'PY'
import re, sys
html = open(sys.argv[1], encoding="utf-8", errors="replace").read()
for m in re.finditer(r'data-upload_id="(\d+)"', html):
    if "EGGNOGG+ Windows" in html[m.start():m.start() + 900]:
        print(m.group(1)); break
PY
)
  [ -n "$upload" ] || { echo "could not find the 'EGGNOGG+ Windows' upload on $PAGE" >&2; exit 1; }
  curl -fsS -m 60 -b "$jar" -c "$jar" -X POST --data-urlencode "csrf_token=$csrf" \
    -H 'X-Requested-With: XMLHttpRequest' -H "Referer: $PAGE" -o "$WORK/file.json" \
    "$PAGE/file/$upload?source=view_game&as_props=1&after_download_lightbox=true"
  url=$(python3 -c "import json,sys; print(json.load(open(sys.argv[1]))['url'])" "$WORK/file.json")
  curl -fsSL -m 180 -o "$WORK/eggnoggplus-win.zip" "$url"
  rm -f "$jar" "$WORK/page.html" "$WORK/dl.json" "$WORK/dlpage.html" "$WORK/file.json"
fi

rm -rf "$OUT/vanilla" "$OUT/yule.new"
python3 - "$WORK/eggnoggplus-win.zip" "$OUT" <<'PY'
import sys, zipfile, pathlib, shutil
archive, out = zipfile.ZipFile(sys.argv[1]), pathlib.Path(sys.argv[2])
for info in archive.infolist():
    parts = pathlib.PurePosixPath(info.filename).parts
    if info.filename.startswith("/") or ".." in parts:
        raise SystemExit(f"unsafe path in archive: {info.filename}")
archive.extractall(out / "unpack")
shutil.move(str(out / "unpack" / "eggnoggplus-win"), str(out / "vanilla"))
shutil.rmtree(out / "unpack")
PY
cp -r "$OUT/vanilla" "$OUT/yule.new"
mv "$OUT/yule.new/SDL2.dll" "$OUT/yule.new/SDL2_real.dll"

curl -fsS -m 60 -o "$WORK/latest.json" "$CHANNEL"
python3 - "$WORK/latest.json" "$OUT/yule.new" <<'PY'
import hashlib, json, pathlib, subprocess, sys
manifest = json.load(open(sys.argv[1], encoding="utf-8-sig"))
dest = pathlib.Path(sys.argv[2])
for entry in manifest["files"]:
    name = entry["path"]
    if "/" in name or "\\" in name or name.startswith("."):
        raise SystemExit(f"unexpected path in release manifest: {name}")
    data = subprocess.run(["curl", "-fsS", "-m", "600", manifest["base"] + name],
                          capture_output=True, check=True).stdout
    if len(data) != entry["size"] or hashlib.sha256(data).hexdigest() != entry["sha256"]:
        raise SystemExit(f"hash or size mismatch for {name}")
    (dest / name).write_bytes(data)
print("Yule", manifest["version"], "runtime verified")
PY
mkdir -p "$OUT/yule.new/mods" "$OUT/yule.new/maps"
# Keep the test install offline-quiet: no update prompts, no Discord, no log window.
printf 'auto_update=0\nshow_log_console=0\ndiscord_presence=0\n' > "$OUT/yule.new/mods/modframework.cfg"
rm -rf "$OUT/yule" && mv "$OUT/yule.new" "$OUT/yule"
echo "test install ready: $OUT/yule (vanilla copy: $OUT/vanilla)"
