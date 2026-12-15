-- How loud is a tape played under the cover? The game's synth cannot be muted
-- from a mod, so every jump and stab of a baked tape sounds at once.
-- Timeline (run with AUDIO=<file.wav>): 3 s still, 5 s of live play (hops and
-- stabs on the spot), 3 s still, the same 300 ticks baked, 4 s still, a
-- 3600-tick bake of the same pattern, 5 s still.
return function(dev)
  local A, game = dev.arcade, dev.game
  dev.wait_until(function() return A.state == "hub" end)
  A.go("f1_steps")
  dev.wait_until(function() return A.state == "card" end, 300)
  dev.wait(20)
  dev.hold("jump", 2)
  dev.wait_until(function() return A.state == "ready" end, 20)
  local function pattern(t)
    local m = 0
    if t % 40 < 3 then m = m + 0x02 end           -- a hop
    if t % 25 == 10 then m = m + 0x01 end          -- a stab
    if t % 90 == 50 then m = m + 0x10 end          -- a duck
    return m
  end
  dev.log("mark still_1", os.time())
  dev.wait(180)
  dev.log("mark live", os.time())
  for t = 1, 300 do dev.hold(pattern(t), 1) end
  A.retry()
  dev.log("mark still_2", os.time())
  dev.wait(180)
  local list = {}
  for t = 1, 3600 do list[t] = pattern(t) end
  dev.log("mark bake_300", os.time())
  A.bake(list, 300)
  dev.wait(240)
  dev.log("mark bake_3600", os.time())
  A.bake(list, 3600)
  dev.wait(300)
  dev.log("mark end", os.time())
end
