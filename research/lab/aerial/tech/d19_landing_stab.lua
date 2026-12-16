-- WORKS 19: armed standing jump; attack on the landing tick 37 gives a stab at once; on tick 36 it gives the slow air wind-up. (10.1)
return function(lab)
  local D = lab.include("dlib")
  D.pair(lab, 600, 400, true, false)
  local base = lab.save()
  local s37, s36
  D.run(lab, 38, function(t) if t == 1 then return "jump" end; if t == 37 then return "attack" end; return "" end)
  s37 = D.st(lab, 0)
  lab.load(base)
  D.run(lab, 38, function(t) if t == 1 then return "jump" end; if t == 36 then return "attack" end; return "" end)
  s36 = D.st(lab, 0)
  return D.ok(lab, 19, "landing stab", s37 == "stab" and s36 == "throw", ("press on 37 -> %s on 38; press on 36 -> %s"):format(s37, s36))
end
