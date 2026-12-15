#!/usr/bin/env python3
"""Copy the research reports and the lab scripts from a session's scratch folder into the
repository (research/tech and research/lab), leaving out everything that is not ours to
publish: disassembly, downloaded pages, string dumps of binaries, screenshots, raw audio.

    tools/arcade/save_research.py <scratch folder>
"""
import os, shutil, sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
S = sys.argv[1]
KEEP_EXT = {".lua", ".py", ".md", ".sh", ".txt", ".json", ".map"}
SKIP_NAMES = {"dllstrings.txt", "sdl2_strings.txt"}
MAX_BYTES = 100 * 1024


def copy_tree(src, dst, top_only=False, exts=KEEP_EXT):
    count = 0
    for folder, dirs, files in os.walk(src):
        if top_only:
            dirs[:] = []
        for name in files:
            path = os.path.join(folder, name)
            if os.path.splitext(name)[1] not in exts or name in SKIP_NAMES:
                continue
            if os.path.islink(path) or os.path.getsize(path) > MAX_BYTES:
                continue
            target = os.path.join(dst, os.path.relpath(path, src))
            os.makedirs(os.path.dirname(target), exist_ok=True)
            shutil.copy2(path, target)
            count += 1
    return count


n_tech = copy_tree(os.path.join(S, "research"), os.path.join(ROOT, "research", "tech"), top_only=True, exts={".md", ".sh", ".py"})
n_lab = copy_tree(os.path.join(S, "lab"), os.path.join(ROOT, "research", "lab"))
n_tests = copy_tree(os.path.join(S, "arcade"), os.path.join(ROOT, "tools", "arcade", "tests"), top_only=True, exts={".lua"}) if os.path.isdir(os.path.join(S, "arcade")) else 0
print("research/tech: %d files, research/lab: %d files, tools/arcade/tests: %d files" % (n_tech, n_lab, n_tests))
