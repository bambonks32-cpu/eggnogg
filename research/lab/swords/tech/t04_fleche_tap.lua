-- Fleche: while running, tap attack -> throw wind-up, fleche (stab with hop) on wind-up tick 7; holding 15+ throws.
return function(lab)
  local C = lab.include("common"); C.setup(lab)
  C.duel(400, { x0 = 560 })
  local r = C.go(40, function(t) if t == 21 then return "right+attack" end; return "right" end, nil)
  local ok = C.seq(r, 0):find("21W,27T") ~= nil and C.armed(0)
  lab.note(("RESULT t04_fleche_tap %s (seq %s)"):format(ok and "ok" or "FAIL", C.seq(r, 0)))
end
