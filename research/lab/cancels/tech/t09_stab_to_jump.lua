-- Stab to jump: jump pressed on stab ticks 15-24 jumps on tick 24
return function(lab) local D = lab.include("D").init(lab)
  D.setup(600, 1, true, 1040, -1, true)
  local r = D.rec(30, function(t) return t == 1 and "attack" or (t == 20 and "jump" or nil) end)
  local s = D.first(r, function(x) return x.l == "j" end)
  D.res("t09_stab_to_jump", s == 24, "jump on tick " .. tostring(s))
end
