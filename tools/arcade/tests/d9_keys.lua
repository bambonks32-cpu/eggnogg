-- Real key presses (xdotool), not injected buttons: which keys reach the Arcade,
-- and as which button? Runs in the hall and never opens the pause menu.
return function(dev)
  local A, game = dev.arcade, dev.game
  local G = mod.game
  local function p0() return game.player(0) end
  dev.wait_until(function() return A.state == "hub" end)
  dev.real()
  dev.wait(30)
  dev.log("ui state", mod.ui.state_name(), "p0", p0().x, p0().y)

  -- What the devices report over n drawn frames (each different reading once).
  local function watch(label, n)
    local seen = {}
    for _ = 1, n do
      local key = ("raw0 %d raw1 %d | arcade reads %d"):format(G.poll_cmds_raw(0, 2), G.poll_cmds_raw(1, 2), game.buttons())
      if not seen[key] then seen[key] = true dev.log(label, key) end
      dev.wait_frames(1)
    end
  end

  watch("idle", 20)
  local x0 = p0().x
  dev.keys("keydown d")
  watch("d held", 40)
  dev.keys("keyup d")
  watch("d released", 10)
  dev.log("moved by", p0().x - x0, "with d (player 1's right)")
  x0 = p0().x
  dev.keys("keydown Left")
  watch("Left held", 40)
  dev.keys("keyup Left")
  watch("Left released", 10)
  dev.log("moved by", p0().x - x0, "with the Left cursor key (player 2's left)")
  local e = game.pose(1)
  dev.log("player 1 (in its closet) x", e and e.x)

  dev.events()
  for _, key in ipairs({ "b", "v", "c", "n", "space", "Shift_L", "Control_L", "period", "comma", "slash", "m", "Return", "Tab", "w", "s", "Up", "Down" }) do
    dev.keys("keydown " .. key)
    watch(key, 10)
    dev.keys("keyup " .. key)
    watch(key .. " up", 6)
    dev.log(key, "-> events", dev.events(), "| ui", mod.ui.state_name(), "arcade", A.state)
    if mod.ui.state_name() ~= "game" then dev.log("left the game state, stopping") return end
  end
end
