-- The result screen's buttons and the ghost that is raced.
--   left and right take the choice round (yours, the developer's, none); it is
--   kept in the mod's storage; the ghost just chosen runs the room once more,
--   the view goes with it and comes back; a run made with a ghost in the room
--   takes exactly as long as without; down leads to the hall; the menu button,
--   held all the way there, does not open the game's pause menu in the hall.
-- Run it twice, the second time with KEEP=1: the choice must have been kept.
return function(dev)
  local A, game, rooms, store = dev.arcade, dev.game, dev.rooms, dev.store
  local bad = 0
  local function check(what, ok, ...)
    if not ok then bad = bad + 1 end
    dev.log(ok and "ok  " or "BAD ", what, ...)
  end
  local function press(what)
    dev.hold(what, 2)
    dev.wait(2)
  end
  local function card()
    dev.wait_until(function() return A.state == "card" end, 900)
    dev.wait(30)
    dev.hold("jump", 2)
    dev.wait_until(function() return A.state == "ready" end, 20)
    dev.wait(10)
  end
  local function run(lazy)
    local list, len = dev.tape.unpack(rooms[A.room_id].tape)
    dev.wait(4)
    if lazy > 0 then dev.hold("down", lazy) end
    for t = 1, len + 300 do
      if A.state ~= "run" and A.state ~= "ready" then break end
      dev.set(list[t] or list[len])
      dev.step()
    end
    dev.set(nil)
    return A.result and A.result.ticks
  end
  local function again()
    press("jump")
    dev.wait_until(function() return A.state == "ready" end, 60)
    dev.wait(10)
  end
  -- where the view is, measured from the player
  local function view_off()
    local p, v = game.player(0), A.view
    return math.abs(v.x - p.x), math.abs(v.y - p.y)
  end

  dev.wait_until(function() return A.state == "hub" end)
  local kept = tonumber(store.note("ghost"))
  if kept then
    check("the choice of the session before is still made", A.ghost == kept, "note", kept, "ghost", A.ghost)
  else
    check("a first session races the player's own ghost", A.ghost == 1, "ghost", A.ghost)
  end
  dev.wait(30)

  A.go("f1_hurdles")                  -- a room wider than the picture
  card()
  local slow = run(30)
  check("a run", slow ~= nil, "ticks", slow)
  dev.wait(A.PROMPTS - A.since - 6)
  local before = A.ghost
  press("right")                      -- too early: what can be pressed is not written yet
  check("left and right wait for the prompts", A.ghost == before, "ghost", A.ghost)
  dev.wait(12)

  -- round once with right, and back with left
  local seen = {}
  for i = 1, 3 do
    press("right")
    seen[i] = A.ghost
  end
  check("right goes round", seen[1] == before % 3 + 1 and seen[2] == seen[1] % 3 + 1 and seen[3] == before, "from", before, "to", seen[1], seen[2], seen[3])
  press("left")
  check("left goes back", A.ghost == (before - 2) % 3 + 1, "ghost", A.ghost)
  check("the choice is written down", tonumber(store.note("ghost")) == A.ghost, "note", store.note("ghost"))

  -- the developer's ghost, watched
  while A.ghost ~= 2 do press("right") end
  local w = A.watch
  check("the developer's ghost is to be watched", w ~= nil and w.len == #dev.ghost.unpack(dev.ghost.load(game.path("dev/f1_hurdles.txt")), "f1_hurdles", rooms.f1_hurdles), "length", w and w.len)
  dev.wait_until(function() return A.watch and A.watch.from end, 60)
  check("it sets off within the wait", A.watch and A.watch.from ~= nil, "waited", A.watch and A.watch.from and A.watch.from - A.watch.at)
  local start = game.player(0)
  local dx0 = view_off()
  local closet = rooms._maps[rooms.f1_hurdles.map].closets[1]
  dev.wait(60)
  local x1 = A.watch.x
  dev.wait(60)
  local x2, own = A.watch.x, game.pose(1)
  check("it runs", x1 and x2 and x2 - x1 > 60, "x", x1, x2)
  -- (the ghost is player 1 only while a frame is drawn: a script, like the game, never meets it)
  check("on a tick player 1 is itself, in its closet", own and math.abs(own.x - closet[1]) < 2, "x", own and own.x, "closet", closet[1])
  check("the player has not moved", game.player(0).x == start.x and game.player(0).y == start.y)
  check("the view went with it", dx0 > 100, "the view was away from the player by", dx0)
  dev.wait_until(function() return not A.watch end, 600)
  check("the watching ends", not A.watch, "result tick", A.since)
  dev.wait(60)
  local dx1, dy1 = view_off()
  check("the view is back on the player", dx1 < 130 and dy1 < 80, dx1, dy1)

  -- a run with the developer's ghost in the room is the same run
  again()
  local with_ghost = run(30)
  check("the same buttons take the same time with the developer's ghost in the room", with_ghost == slow, slow, with_ghost)
  dev.wait(A.PROMPTS + 6)
  while A.ghost ~= 3 do press("right") end
  check("no ghost: nothing to watch", A.watch == nil)
  again()
  local without = run(30)
  check("... and with none", without == slow, slow, without)

  -- down leads to the hall
  dev.wait(A.PROMPTS + 6)
  press("down")
  check("down leaves", A.state == "leaving", A.state)
  dev.wait_until(function() return A.state == "hub" end, 600)
  check("... to the hall", A.state == "hub")
  dev.wait(60)

  -- the menu button held all the way to the hall
  A.go("f1_line")
  card()
  dev.set(0x40)
  local shown
  for t = 1, 240 do
    dev.step()
    if A.state ~= "ready" and not shown then shown = t end
    if A.state == "hub" and t > 200 then break end
  end
  check("held, the menu button leaves after its ticks", shown == A.HOLD_TO_LEAVE, "left on tick", shown)
  check("... and the hall is not paused by the hold", A.state == "hub" and game.playing() and mod.ui.state_name() == "game", A.state, mod.ui.state_name())
  dev.set(nil)
  dev.wait(20)

  -- the choice for the next session: the developer's
  A.go("f1_line")
  card()
  run(0)
  dev.wait(A.PROMPTS + 6)
  while A.ghost ~= 2 do press("left") end
  dev.wait(10)
  dev.log(bad == 0 and "ALL OK" or (bad .. " BAD"), "the choice left behind:", A.ghost, "note", store.note("ghost"))
end
