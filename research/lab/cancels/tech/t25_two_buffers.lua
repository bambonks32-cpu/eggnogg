-- Two buffers: jump on stab tick 15 and attack on tick 20 -> attack wins (stab at 24), the jump is lost
return function(lab) local D = lab.include("D").init(lab)
  D.setup(800, 1, true, 1000, -1, true)
  local r = D.rec(60, function(t) if t == 1 or t == 20 then return "attack" end if t == 15 then return "jump" end return nil end)
  local j = D.first(r, function(x) return x.l == "j" end)
  D.res("t25_two_buffers", r[24].l == "b" and r[24].tm == 0 and j == nil, ("tick24 %s, jump %s"):format(r[24].l, tostring(j)))
end
