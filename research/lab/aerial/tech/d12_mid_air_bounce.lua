-- WORKS 12: p0 falls from 80 px over p1; p1 jumps on tick 5: p0 bounces off p1's head while p1 is airborne (a mid-air bounce),
-- and the airborne p1 is NOT squashed by it (a squash only comes from a later bounce on the grounded p1). (7.4)
return function(lab)
  local D = lab.include("dlib")
  D.pair(lab, 600, 200, false, false)
  lab.place(0, { x = 800, y = D.FY - 80, vx = 0, vy = 0 })
  local bt, air1, sqt, sqair, pv = nil, nil, nil, nil, 0
  D.run(lab, 60, nil, function(t) return t == 5 and "jump" or "" end, function(t)
    local p = lab.p(0)
    if not bt and pv > 0 and p.vy < 0 then bt = t; air1 = not lab.p(1).grounded end
    pv = p.vy
    if not sqt and D.squashed(lab, 1) then sqt = t; sqair = not lab.p(1).grounded end
  end)
  return D.ok(lab, 12, "mid-air bounce", bt and air1 and (sqt == nil or sqt > bt + 2), ("bounce t%s with p1 airborne %s; p1 squashed from t%s (airborne then: %s)"):format(tostring(bt), tostring(air1), tostring(sqt), tostring(sqair)))
end
