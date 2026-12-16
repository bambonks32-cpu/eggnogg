-- Duck-release jump: release down and press up+jump during the duck lock -> jump on tick 16
return function(lab) local D = lab.include("D").init(lab)
  D.setup(600, 1, true, 1040, -1, true)
  local r = D.rec(20, function(t) if t == 1 then return "down+jump" end if t < 10 then return "down" end if t == 10 then return "up+jump" end return "up" end)
  local s = D.first(r, function(x) return x.l == "j" end)
  D.res("t12_duck_release_jump", s == 16, "jump on tick " .. tostring(s))
end
