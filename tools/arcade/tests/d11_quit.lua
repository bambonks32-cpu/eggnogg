-- Leaving the match and coming back, with real keys and the mouse: Ctrl+Q in
-- the middle of a run, then QUIT in the pause menu. Each time the Arcade must
-- switch itself off, and start cleanly when launched again.
return function(dev)
  local A, game = dev.arcade, dev.game
  local function ui() return mod.ui.state_name() end
  local function where() return ("ui %s | arcade %s tick %d"):format(ui(), A.state, A.tick) end
  local function frames_until(what, fn, limit)
    for i = 1, limit or 600 do
      if fn() then dev.log(what, "after", i, "frames:", where()) return true end
      dev.wait_frames(1)
    end
    dev.log(what, "NEVER:", where())
    return false
  end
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

  dev.wait_until(function() return A.state == "hub" end)
  dev.real()
  into_room()

  dev.log("--- Ctrl+Q in the middle of a run")
  dev.keys("keydown d")
  frames_until("running", function() return A.state == "run" and A.tick >= 20 end)
  dev.keys("keydown Control_L", "keydown q")
  dev.wait_frames(6)
  dev.keys("keyup q", "keyup Control_L", "keyup d")
  frames_until("the title", function() return ui() == "main" end, 300)
  dev.wait_frames(60)
  dev.log("on the title:", where(), A.state == "off" and "ARCADE OFF" or "ARCADE STILL ON")
  dev.snap("quit_title")

  dev.log("--- launched again")
  A.launch()
  frames_until("the hall", function() return A.state == "hub" end, 900)
  dev.wait_frames(30)
  dev.snap("quit_hall_again")
  into_room()
  -- a run to the end (the developer's, by the script: this test is about leaving, not about playing)
  dev.script()
  dev.wait(3)                 -- (from frames back to ticks: the first button must go out on a tick of its own)
  local list, len = dev.tape.unpack(dev.rooms.f1_line.tape)
  for t = 1, len + 120 do
    if A.state == "won" then break end
    dev.set(list[t] or list[len])
    dev.step()
  end
  dev.set(nil)
  dev.real()
  dev.log("finished in", A.result and A.result.ticks, "best", A.best.f1_line and A.best.f1_line.ticks)
  dev.wait_frames(80)

  dev.log("--- the pause menu's QUIT, on the result screen")
  tap("Escape")
  frames_until("pause menu", function() return ui() == "options_paused" end, 120)
  dev.wait_frames(20)
  dev.keys("mousemove 270 95", "click 1")
  frames_until("the title", function() return ui() == "main" end, 300)
  dev.wait_frames(60)
  dev.log("on the title:", where(), A.state == "off" and "ARCADE OFF" or "ARCADE STILL ON")

  dev.log("--- launched a third time")
  A.launch()
  frames_until("the hall", function() return A.state == "hub" end, 900)
  dev.wait_frames(30)
  into_room()
  dev.log("best kept:", A.best.f1_line and A.best.f1_line.ticks, "ghost", A.best.f1_line and A.best.f1_line.poses and #A.best.f1_line.poses)
  dev.snap("quit_third")
end
