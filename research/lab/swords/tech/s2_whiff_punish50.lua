-- s2 guaranteed whiff punish: p0 stabs at nothing from gap 50 (t1). p1 holds up from t8 and stabs at t12 (contact+11):
-- p0 dies whatever it does from t2 (8 escapes). Window: high or low stab at +9..+13.
return function(lab)
  local C = lab.include("s2c"); C.setup(lab)
  local function esc(E)
    if E == "H" then return function() return "up" end end
    if E == "L" then return function() return "down" end end
    if E == "jb" then return function(t) return (t % 2 == 0) and "left+jump" or "left" end end
    if E == "sa" then return function(t) return (t % 2 == 0) and "attack" or "" end end
    if E == "du" then return function(t) return (t % 3 == 0) and "down+jump" or "down" end end
    if E == "wb" then return function() return "left" end end
    return function() return "" end
  end
  local killed, det = 0, {}
  for _, E in ipairs({ "pas", "H", "M", "L", "jb", "sa", "du", "wb" }) do
    C.duel2(50)
    local e = esc(E)
    local in0 = function(t) if t == 1 then return "attack" end; if E == "pas" then return "" end; return e(t) end
    local r = C.trial(160, in0, C.sched({ { 8, 300, "up" }, { 12, 12, "up+attack" } }))
    if r.d0 and not r.d1 then killed = killed + 1 end
    det[#det + 1] = E .. "=" .. C.oc(r)
  end
  lab.note(("RESULT s2_whiff_punish50 %s (%d/8: %s)"):format(killed == 8 and "WORKS" or "FAILS", killed, table.concat(det, " ")))
end
