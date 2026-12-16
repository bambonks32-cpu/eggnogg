-- Real keys in a room: the pause menu and the game's own pause key during a
-- run (the run must start over), the menu button (tap = again, hold = hall;
-- in the hall it is the game's own pause, but not for the hold that led there),
-- and F5 (the match starts over: back to the hall).
return function(dev)
  local A, game = dev.arcade, dev.game
  local function ui() return mod.ui.state_name() end
  local function where() return ("ui %s | arcade %s tick %d | x %.1f"):format(ui(), A.state, A.tick, game.player(0).x) end
  local function frames_until(what, fn, limit)
    for i = 1, limit or 600 do
      if fn() then dev.log(what, "after", i, "frames:", where()) return true end
      dev.wait_frames(1)
    end
    dev.log(what, "NEVER:", where())
    return false
  end
  -- A key held for a few frames, as a finger does (an instant press can fall between two reads).
  local function tap(key, frames)
    dev.keys("keydown " .. key)
    dev.wait_frames(frames or 5)
    dev.keys("keyup " .. key)
    dev.wait_frames(3)
  end
  local function into_room()
    A.go("f1_line")
    frames_until("card", function() return A.state == "card" end)
    dev.wait_frames(40)
    tap("v")
    frames_until("ready", function() return A.state == "ready" end)
    dev.wait_frames(10)
  end
  local function run_for(ticks)
    dev.keys("keydown d")
    return frames_until("running", function() return A.state == "run" and A.tick >= ticks end)
  end
  local function started_over() return A.state == "ready" and A.tick == 0 and "STARTED OVER" or "NOT STARTED OVER" end

  dev.wait_until(function() return A.state == "hub" end)
  dev.real()
  into_room()

  dev.log("--- Escape during a run")
  run_for(25)
  tap("Escape")
  frames_until("pause menu", function() return ui() ~= "game" end, 120)
  dev.wait_frames(30)
  dev.snap("pause_run")
  dev.log("in the pause menu:", where())
  dev.keys("keyup d")
  tap("d") tap("a")                        -- moving about in the menu must not reach the room
  dev.log("after keys in the menu:", where())
  tap("Escape")
  frames_until("resumed", function() return ui() == "game" end, 240)
  dev.wait_frames(20)
  dev.log("after the pause:", where(), started_over())

  dev.log("--- the menu button (p), tapped during a run")
  run_for(25)
  tap("p")
  dev.wait_frames(10)
  dev.log("after the tap:", where(), started_over())
  dev.keys("keyup d")
  dev.wait_frames(10)

  dev.log("--- the game's own pause key (F10) during a run")
  run_for(25)
  local before = A.tick
  tap("F10")
  dev.wait_frames(40)
  dev.log("40 frames after F10:", where(), "(the run was at", before .. ")")
  dev.snap("pause_f10")
  tap("F10")
  dev.wait_frames(30)
  dev.log("after F10 again:", where())
  dev.keys("keyup d")
  dev.wait_frames(20)
  dev.log("keys released:", where(), started_over())

  dev.log("--- the menu button held")
  run_for(20)
  dev.keys("keydown p")
  frames_until("left for the hall", function() return A.state == "leaving" or A.state == "settle" or A.state == "hub" end, 200)
  dev.keys("keyup p", "keyup d")
  frames_until("in the hall", function() return A.state == "hub" end, 300)
  dev.wait_frames(30)
  dev.log("in the hall:", where())

  dev.log("--- the menu button held all the way into the hall, then pressed anew there")
  into_room()
  dev.keys("keydown p")
  frames_until("in the hall", function() return A.state == "hub" end, 600)
  dev.wait_frames(60)
  dev.log("still held in the hall:", where(), ui() == "game" and "NOT PAUSED" or "PAUSED BY THE HOLD")
  dev.keys("keyup p")
  dev.wait_frames(20)
  tap("p")
  frames_until("pause menu", function() return ui() ~= "game" end, 120)
  dev.log("pressed anew:", where(), ui() ~= "game" and "PAUSED" or "NOT PAUSED")
  tap("Escape")
  frames_until("resumed", function() return ui() == "game" end, 240)
  dev.wait_frames(20)

  dev.log("--- F5 in a room")
  into_room()
  run_for(20)
  dev.keys("keyup d")
  tap("F5")
  frames_until("the hall again", function() return A.state == "hub" end, 600)
  dev.wait_frames(40)
  dev.log("after F5:", where(), "countdown", game.countdown())
  dev.snap("after_f5")
end
