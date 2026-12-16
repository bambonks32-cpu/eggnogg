-- s2 disarm then running attack: press disarm at gap 20 (hold up, attack t4), then from contact+41 run toward and mash attack.
-- The unarmed victim dies whatever it does (8 escapes tested).
return function(lab)
  local C = lab.include("s2c"); C.setup(lab)
  local function esc(E)
    if E == "H" then return function() return "up" end end
    if E == "L" then return function() return "down" end end
    if E == "jb" then return function(t) return (t % 2 == 0) and "right+jump" or "right" end end
    if E == "sa" then return function(t) return (t % 2 == 0) and "attack" or "" end end
    if E == "du" then return function(t) return (t % 3 == 0) and "down+jump" or "down" end end
    if E == "wb" then return function() return "right" end end
    return function() return "" end
  end
  C.duel2(20); local blob = lab.save()
  local r = C.trial(60, C.sched({ { 1, 99, "up" }, { 4, 4, "attack" } }), nil)
  local c = r.l1
  if not c then lab.note("RESULT s2_disarm_runthrow FAILS (no disarm: " .. C.oc(r) .. ")"); return end
  local killed, det = 0, {}
  for _, E in ipairs({ "pas", "H", "M", "L", "jb", "sa", "du", "wb" }) do
    lab.load(blob)
    local n = c + 41
    local in0 = C.sched({ { 1, n - 1, "up" }, { 4, 4, "attack" }, { n, 300, "right" }, { n + 1, n + 17, "attack" } })
    local e = esc(E)
    local in1 = function(t) if E == "pas" or t <= c then return "" end; return e(t) end
    local rr = C.trial(200, in0, in1)
    if rr.d1 and not rr.d0 then killed = killed + 1 end
    det[#det + 1] = E .. "=" .. C.oc(rr)
  end
  lab.note(("RESULT s2_disarm_runthrow %s (disarm t%d, %d/8 killed: %s)"):format(killed == 8 and "WORKS" or "FAILS", c, killed, table.concat(det, " ")))
end
