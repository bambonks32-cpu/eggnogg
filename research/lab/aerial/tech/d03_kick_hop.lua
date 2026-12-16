-- WORKS 03: unarmed standing jump, attack 2 ticks before landing (tick 35): a forward hop; ends >= 25 px further than a plain jump. (2.1)
return function(lab)
  local D = lab.include("dlib")
  D.pair(lab, 600, 400, false, false)
  local base = lab.save()
  D.run(lab, 70, function(t) return t == 1 and "jump" or "" end)
  local plain = lab.p(0).x
  lab.load(base)
  D.run(lab, 70, function(t) if t == 1 then return "jump" end; if t == 35 then return "attack" end; return "" end)
  local hop = lab.p(0).x
  return D.ok(lab, 3, "kick hop", hop - plain >= 25, ("plain x %.1f, hop x %.1f (+%.1f)"):format(plain, hop, hop - plain))
end
