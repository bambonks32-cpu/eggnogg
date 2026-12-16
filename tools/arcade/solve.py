#!/usr/bin/env python3
"""Find the developer runs of the Arcade's rooms by search, in the game.

    tools/arcade/solve.py [room ...] [--budget SECONDS] [--instance N] [--seed N]
    tools/arcade/solve.py --check [--instance N]

Without room names: every room that has a route (`route:` lines in its file, see
build_map.py) and no run of its current version yet. The search itself is
tools/arcade/solve.lua, a test script that runs inside the game (tools/arcade/run.sh);
this wrapper hands it the rooms and their routes, and files what it finds:

    tools/arcade/dev/<room>.txt     "<room hash> <ticks> <tape> <the fastest route's ticks> <the
                                    first route's tape>" (build_map.py takes the room's developer
                                    time from here, and its teacher: the first route that finishes
                                    is what the room's card shows, so put the intended way first)
    mods/arcade/dev/<room>.txt      what the run looked like: the developer's ghost

A search starts from the run found last time, so running it again never makes a room
slower. A room that was changed or moved starts from the run of its last version too,
where those buttons still finish it. --check plays every developer run in a newly started game and compares it
with its ghost file (tools/arcade/tests/check_dev.lua): do that after any change to
the rooms or to how the mod sets a room up.

The game runs for about BUDGET seconds per room (default 60); start long searches in
the background.
"""
import argparse, json, os, shutil, subprocess, sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", ".."))
sys.path.insert(0, HERE)
import build_map

DEV = os.path.join(ROOT, "tools", "arcade", "dev")
GHOSTS = os.path.join(ROOT, "mods", "arcade", "dev")
STARTUP, PER_ROOM = 45, 15      # seconds the game takes to get going, and around each room's search


def run(script, instance, timeout):
    done = subprocess.run([os.path.join(HERE, "run.sh"), script, str(instance), str(int(timeout))], cwd=ROOT)
    out = os.path.join(ROOT, ".game", "inst", str(instance), "out", "arcade_%s.txt" % os.path.splitext(os.path.basename(script))[0])
    return done.returncode == 0, (open(out, errors="replace").read() if os.path.exists(out) else "")


def main():
    ap = argparse.ArgumentParser(description="Find the developer runs of the Arcade's rooms.")
    ap.add_argument("rooms", nargs="*", help="rooms to search (default: every room with a route and no current run)")
    ap.add_argument("--budget", type=float, default=60, help="seconds of search per room")
    ap.add_argument("--instance", type=int, default=1, help="which test game to use (.game/inst/N)")
    ap.add_argument("--seed", type=int, default=1, help="seed of the search's random changes")
    ap.add_argument("--check", action="store_true", help="replay every developer run in a new game instead")
    args = ap.parse_args()

    if args.check:
        ok, text = run(os.path.join(HERE, "tests", "check_dev.lua"), args.instance, 110)
        print(text, end="")
        sys.exit(0 if ok and "FAILED" not in text else 1)

    build_map.main()
    chambers = {ch["id"]: ch for ch in (build_map.read_chamber(os.path.join(build_map.SRC, f))
                                        for f in sorted(os.listdir(build_map.SRC)) if f.endswith(".txt"))}
    _, places = build_map.find_places(list(chambers.values()))

    def current(cid):
        return build_map.developer_run(cid, build_map.room_hash(chambers[cid], places[cid])) is not None

    for cid in args.rooms:
        if cid not in chambers:
            sys.exit("no room %s" % cid)
    todo = args.rooms or [cid for cid, ch in sorted(chambers.items()) if ch["routes"] and not current(cid)]
    todo = [cid for cid in todo if chambers[cid]["routes"] or os.path.exists(os.path.join(DEV, cid + ".txt"))]
    if not todo:
        sys.exit("nothing to search: every room with a route has a run of its current version")

    def earlier(cid):
        # the tape of a run made for another version of the room: one more place to start from
        path = os.path.join(DEV, cid + ".txt")
        if current(cid) or not os.path.exists(path):
            return ""
        return ", old = %s" % json.dumps(open(path).read().split()[2])

    jobs = ", ".join("{ id = %s, routes = { %s }%s }" % (json.dumps(cid), ", ".join(
        "{ %s }" % ", ".join(json.dumps(step) for step in route) for route in chambers[cid]["routes"]), earlier(cid)) for cid in todo)
    work = os.path.join(ROOT, ".game", "inst", str(args.instance))
    os.makedirs(work, exist_ok=True)
    script = os.path.join(work, "solve_job.lua")
    with open(script, "w") as f:
        f.write("local JOBS = { %s }\nlocal BUDGET = %r\nlocal SEED = %d\n" % (jobs, args.budget, args.seed))
        f.write(open(os.path.join(HERE, "solve.lua")).read())
    print("searching %s: %g s each, instance %d" % (", ".join(todo), args.budget, args.instance), flush=True)
    ok, text = run(script, args.instance, STARTUP + len(todo) * (args.budget + PER_ROOM))
    print(text, end="")

    mod = os.path.join(work, "yule", "mods", "arcade")
    os.makedirs(DEV, exist_ok=True)
    os.makedirs(GHOSTS, exist_ok=True)
    for cid in todo:
        found, ghost = os.path.join(mod, "solved_%s.txt" % cid), os.path.join(mod, "solved_%s.ghost.txt" % cid)
        if not (os.path.exists(found) and os.path.exists(ghost)):
            print("%s: no run found" % cid)
            continue
        shutil.copyfile(found, os.path.join(DEV, cid + ".txt"))
        shutil.copyfile(ghost, os.path.join(GHOSTS, cid + ".txt"))
    build_map.main()
    sys.exit(0 if ok else 1)


if __name__ == "__main__":
    main()
