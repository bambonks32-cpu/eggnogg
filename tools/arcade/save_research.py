#!/usr/bin/env python3
"""Copy the research reports and the lab scripts from a session's scratch folder into the
repository (research/tech and research/lab), leaving out everything that is not ours to
publish: disassembly, downloaded pages, string dumps of binaries, screenshots, raw audio,
copies of the game's own rooms.

    tools/arcade/save_research.py <scratch folder>
"""
import os, shutil, sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
S = sys.argv[1]
KEEP_EXT = {".lua", ".py", ".md", ".sh", ".txt", ".json", ".map"}
SKIP_NAMES = {"dllstrings.txt", "sdl2_strings.txt"}
SKIP_DIRS = {"hzF", "private"}   # re-typed rooms of built-in maps and dumps of them: game data
MAX_BYTES = 100 * 1024


def copy_tree(src, dst, top_only=False, exts=KEEP_EXT):
    count = 0
    for folder, dirs, files in os.walk(src):
        if top_only:
            dirs[:] = []
        dirs[:] = [d for d in dirs if d not in SKIP_DIRS]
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
print("research/tech: %d files, research/lab: %d files" % (n_tech, n_lab))
