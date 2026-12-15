-- t12 throw-and-hop room run (MAP=maps/rooms): enter running; hold right+attack from the crossing tick for 18 ticks (running throw):
-- the passive opponent dies at +46 just as its invulnerability ends. It reappears ~80 px ahead at +172; jump at +190 to clear it.
-- Next room reached at +263 (an empty room takes 250).
return function(lab)
  lab.reset(); lab.kill(1); lab.run(20, nil, nil, { log = false })
  lab.place(0, { x = 1554, facing = 1, vx = 2.5 })
  local cross, kill, ld, cross2
  lab.run(520, function(t)
    local r = cross and t - cross or -1
    if r >= 0 and r < 18 then return "right+attack" end
    if r == 190 then return "right+jump" end
    return "right"
  end, nil, { log = false, each = function(t)
    if not cross and lab.active_room() ~= 2 then cross = t end
    if cross and not kill and lab.p(1).dead then kill = t - cross end
    if cross and not ld and lab.p(0).dead then ld = t - cross end
    if cross and not cross2 and lab.active_room() == 4 then cross2 = t - cross end
  end, stop = function() return cross2 ~= nil or ld ~= nil end })
  lab.note(("t12 kill at +%s, runner died %s, next room at +%s -> %s"):format(tostring(kill), tostring(ld), tostring(cross2),
    (kill and not ld and cross2 and cross2 <= 265) and "WORKS" or "FAILED"))
end
