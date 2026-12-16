-- MAP: geo_flat
-- Air kick -> hop kick chain: running-jump air kick (+22 on hit), then hop kicks re-pressed every 2 ticks from the
-- landing: kills an unarmed opponent who holds UP the whole time on tick 127.
return function(lab)
  lab.reset(); H.put(lab, 1, 1300, -1, false); H.put(lab, 0, 1256, 1, false)
  lab.run(22, nil, nil, { log = false })
  local land, hit1, dead
  lab.run(200, function(t)
    if t == 1 then return "jump+right" end
    if t == 15 then return "right+attack" end
    if land then if t >= land and (t - land) % 2 == 0 then return "right+attack" end return "right" end
    return t < 15 and "right" or nil
  end, function(t) if hit1 and t > hit1 then return "up" end end, { log = false, stop = function() return lab.p(1).dead end, each = function(t)
    if not hit1 and H.hp(lab, 1) < 100 then hit1 = t end
    if t > 5 and lab.p(0).grounded and not land then land = t end
    if lab.p(1).dead then dead = dead or t end
  end })
  H.res(lab, dead ~= nil, ("first hit %s, landing %s, victim dead on %s"):format(tostring(hit1), tostring(land), tostring(dead)))
end
