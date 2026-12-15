-- Stab chain: second press on stab tick 15..24 starts the next stab on tick 24 with no stance tick.
return function(lab)
  local C = lab.include("common"); C.setup(lab)
  C.duel(200)
  local s = {}
  lab.run(60, C.taps("", {1, 18}), nil, { log=false, each=function(t) if C.st(0) == "stab" and C.timer(0) == 0 then s[#s+1] = t end end })
  lab.note(("RESULT t03_stab_chain %s (stab starts %s)"):format((s[2] == 24) and "ok" or "FAIL", table.concat(s, ",")))
end
