-- t06 room-entry spawn (MAP=maps/rooms, centre room 1056..1584): the leader crosses the right edge; the opponent (dead or alive) is put
-- at the column centre of leader x + 160 (x=1752 here), frozen 30 ticks, then invulnerable 15; first vulnerable tick = crossing + 44.
-- A stab started at r=36..42 from 30-40 px kills at r=45.
return function(lab)
  lab.reset(); lab.kill(1); lab.run(20, nil, nil, { log = false })
  lab.place(0, { x = 1554, facing = 1, vx = 2.5 })
  local cross, spot, vul, kill
  lab.run(140, function(t) if cross and t - cross == 38 then return "attack+up" end if cross then return "up" end return "right" end, nil, { log = false, each = function(t)
    if not cross and lab.active_room() ~= 2 then cross = t; spot = lab.p(1).x; lab.place(0, { x = spot - 36, facing = 1 }) end
    if cross and not vul and lab.peek(1, 0x7C, "i32") == 0 and lab.peek(1, 0x0D, "u8") == 0 then vul = t - cross end
    if cross and not kill and lab.p(1).dead then kill = t - cross end
  end, stop = function() return kill ~= nil end })
  lab.note(("t06 entry spawn x=%s, vulnerable from +%s, stab at +38 from 36 px kills at +%s -> %s"):format(tostring(spot), tostring(vul), tostring(kill),
    (spot == 1752 and vul == 44 and kill == 45) and "WORKS" or "FAILED"))
end
