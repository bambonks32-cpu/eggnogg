-- Freeze buffer (poked 0x0D=30): a 1-tick attack tap on freeze tick 1 still fires on the first live tick (31)
return function(lab) local D = lab.include("D").init(lab)
  D.setup(700, 1, true, 1040, -1, true)
  lab.poke(0, 0x0D, "u8", 30)
  local r = D.rec(35, function(t) return t == 1 and "attack" or nil end)
  local s = D.first(r, function(x) return x.l == "b" end)
  D.res("t03_freeze_buffer_poke", s == 31, "stab on tick " .. tostring(s))
end
