-- MAP=lab/crossgame/maps/flat5. Buffer through the room-transition freeze: the spawn presses attack on freeze tick 5,
-- the action starts on the first live tick (30). XG-SPN-1
return function(lab)
  lab.reset()
  lab.place(0, { x = 1530, facing = 1, sword = true }); lab.place(1, { x = 1430, facing = 1, sword = true })
  lab.run(3, nil, nil, { log = false })
  lab.kill(1)
  lab.run(80, "right", nil, { log = false, stop = function() return lab.peek(1, 0x0D, "u8") > 0 end })
  local act
  lab.run(60, nil, { { 5, 5, "attack" } }, { log = false, each = function(t)
    if not act and lab.peek(1, 0x158, "u32") == 0x427000 then act = t end end })
  lab.note(("respawn_buffer: throw started at tick %s -> %s"):format(tostring(act), act == 30 and "WORKS" or "FAILED"))
end
