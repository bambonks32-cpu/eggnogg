-- WORKS 20: armed p0 runs 12 ticks from 740 at a mid-guard opponent at 800, jumps on 13, holds back (left) from tick 35 and taps
-- attack on 35 (3 ticks): the air stab turns toward him and kills. (10.5, session 1 a10 cell T=22 k=22)
return function(lab)
  local D = lab.include("dlib")
  D.pair(lab, 740, 60, true, true)
  local L
  D.run(lab, 110, function(t)
    local p = lab.p(0)
    if not L and t > 15 and p.grounded then L = t end
    if L then return "" end
    local s = t < 35 and "right" or "left"
    if t == 13 then s = s .. "+jump" end
    if t >= 35 and t < 38 then s = s .. "+attack" end
    return s
  end)
  return D.ok(lab, 20, "air cross-up", D.dead(lab, 1) and not D.dead(lab, 0), "p1 dead=" .. tostring(D.dead(lab, 1)))
end
