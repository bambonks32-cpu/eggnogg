-- WORKS 14 (map maps/hzmine; mine at x 672..688): victim 16 px right of the mine, attacker 48 px further right kicks on tick 21:
-- the victim is pushed onto the mine, it lights, the blast kills him; the attacker lives. (9.1)
return function(lab)
  local D = lab.include("dlib")
  if D.tile(680, 152) ~= 6 then lab.note("DEMO 14 kick onto mine: SKIPPED (needs maps/hzmine)"); return nil end
  lab.reset()
  lab.place(1, { x = 704, facing = 1, sword = false }); lab.place(0, { x = 752, facing = -1, sword = false })
  D.run(lab, 20)
  local lit = false
  D.run(lab, 170, function(t) local s = t <= 36 and "left" or ""; if t == 1 then s = s .. "+jump" end; if t == 21 then s = s .. "+attack" end; return s end, nil,
    function() for _, th in ipairs(lab.things()) do if th.type == 4 then lit = true end end end)
  return D.ok(lab, 14, "kick onto mine", lit and D.dead(lab, 1) and not D.dead(lab, 0), ("mine lit %s, p1 dead %s, p0 dead %s"):format(tostring(lit), tostring(D.dead(lab, 1)), tostring(D.dead(lab, 0))))
end
