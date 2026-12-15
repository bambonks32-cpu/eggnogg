-- Dump every field of player 0's state on each tick of some play, to see what a ghost file must hold.
return function(dev)
  local A, game = dev.arcade, dev.game
  dev.wait_until(function() return A.state == "hub" end)
  A.go("f1_steps")
  dev.wait_until(function() return A.state == "card" end, 300)
  dev.wait(20)
  dev.hold("jump", 2)
  dev.wait_until(function() return A.state == "ready" end, 20)
  dev.wait(5)
  local out = assert(io.open(mod.get_path("poses_dump.txt"), "w"))
  local function pattern(t)
    local m = 0
    if t < 120 then m = 0x04 elseif t < 200 then m = 0x08 elseif t < 260 then m = 0 else m = 0x04 end
    if t % 40 < 3 then m = m + 0x02 end
    if t % 25 == 10 then m = m + 0x01 end
    if t % 90 == 50 then m = m + 0x10 end
    if t > 300 and t < 330 then m = 0x01 end      -- a held attack: a throw
    return m
  end
  local keys
  for t = 1, 420 do
    dev.hold(pattern(t), 1)
    local p = game.pose(0)
    if p then
      if not keys then
        keys = {}
        for k, v in pairs(p) do if type(v) ~= "table" then keys[#keys + 1] = k end end
        table.sort(keys)
        out:write(table.concat(keys, "\t"), "\n")
      end
      local row = {}
      for i, k in ipairs(keys) do row[i] = tostring(p[k]) end
      out:write(table.concat(row, "\t"), "\n")
    end
  end
  out:close()
  dev.log("dumped", A.state, A.tick)
end
