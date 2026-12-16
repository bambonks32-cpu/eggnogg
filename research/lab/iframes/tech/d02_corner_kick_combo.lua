-- MAP: geo_wall
-- Corner kick combo: victim's back to a wall, up-kick at gap 28, then a second kick pressed 12 ticks after the
-- hit lands while the victim is still stunned, even though the victim holds the matching (up) guard.
return function(lab)
  lab.reset()
  H.put(lab, 1, 1467, -1, false); H.put(lab, 0, 1439, 1, false)
  lab.run(22, "up", nil, { log = false })
  local hits, h, prev = {}, nil, H.hp(lab, 1)
  lab.run(80, function(t) if t == 1 then return "up+attack" end if h and t == h + 12 then return "up+right+attack" end if h and t > h + 6 and t < h + 12 then return "up+right" end return "up" end,
    function(t) if h and t > h then return "up" end end,
    { log = false, each = function(t) local x = H.hp(lab, 1); if x < prev then hits[#hits + 1] = t; h = h or t end; prev = x end })
  H.res(lab, #hits >= 2, ("hits on ticks %s, victim hp %d"):format(table.concat(hits, ","), H.hp(lab, 1)))
end
