-- Buffered stab chain: attack on stab tick 15-24 starts the next stab on tick 24
return function(lab) local D = lab.include("D").init(lab)
  D.setup(600, 1, true, 1040, -1, true)
  local r = D.rec(30, function(t) return (t == 1 or t == 18) and "attack" or nil end)
  D.res("t08_stab_chain", r[24].l == "b" and r[24].tm == 0, ("tick24 %s timer %d"):format(r[24].l, r[24].tm))
end
