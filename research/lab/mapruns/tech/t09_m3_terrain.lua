-- Map 3 terrain only (player 1 dead and parked far away), armed, seed R: end 1618.
return { map = 3, settle_ticks = 0, run = function(lab)
  local D = lab.include("demo")
  local t, st = D.route(lab, "none", false, "jj26@39 jj26@86 jj22@155 jump@242 jj22@265 jj6@379 jj26@461 jj14@713 jj6@786 jj22@846 jump@928 jump@1009 jj18@1139 jj18@1168 jj22@1307 jump@1370 jj26@1506 jj26@1523")
  D.result(lab, "m3_terrain_armed", t == 1618, t, "end " .. tostring(t) .. " " .. lab.include("replay").res(st) .. " splits " .. lab.include("common").fmt_splits(st))
end }
