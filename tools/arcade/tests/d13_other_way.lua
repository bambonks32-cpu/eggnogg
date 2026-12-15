-- The first ticks of the rooms, reached another way than in d12_start.lua:
-- another room of the big room first, and some play before each. The
-- "PLAY <room> <sum>" lines of the two tests must be the same:
--   diff <(grep PLAY out/arcade_d12_start.txt | sort -u) <(grep PLAY out/arcade_d13_other_way.txt | sort -u)
return function(dev)
  local A = dev.arcade
  local function first_tick(id)
    dev.wait_until(function() return A.room_id == id and (A.state == "card" or A.state == "ready" or A.state == "hub") end, 2000)
    dev.wait(3)
    dev.log("PLAY " .. id .. " " .. dev.sum(dev.play_part(A.first_tick())))
  end
  local function play()
    dev.hold("jump", 3) dev.wait(5)
    dev.hold("right", 25) dev.hold("right jump", 14) dev.hold("attack", 6) dev.hold("left jump", 20) dev.hold("down attack", 9)
    dev.wait(7)
  end
  first_tick("hub")
  dev.hold("right", 55) dev.hold("jump", 9) dev.hold("left", 12) dev.wait(11)
  A.go("t_eggs") first_tick("t_eggs") play()
  A.go("t_run") first_tick("t_run") play()
  A.go("t_line") first_tick("t_line") play()
  A.go("hub") first_tick("hub")
  A.go("t_run") first_tick("t_run")
end
