-- WORKS 08: both armed, gap 40, both jump toward each other and fleche 8 ticks after their jump; p0 jumps 6 ticks earlier and wins. (2.6)
return function(lab)
  local D = lab.include("dlib")
  D.pair(lab, 760, 40, true, true)
  D.run(lab, 80, function(t) local s = "right"; if t == 1 then s = s .. "+jump" end; if t == 8 then s = s .. "+attack" end; return s end,
    function(t) local s = "left"; if t == 7 then s = s .. "+jump" end; if t == 14 then s = s .. "+attack" end; return s end)
  return D.ok(lab, 8, "earlier jumper", D.dead(lab, 1) and not D.dead(lab, 0), ("p0 dead %s p1 dead %s"):format(tostring(D.dead(lab, 0)), tostring(D.dead(lab, 1))))
end
