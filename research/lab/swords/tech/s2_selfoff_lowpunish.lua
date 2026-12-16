-- s2 self-offbalance punish: p0 stabs mid into p1's high guard at gap 20 and is thrown off balance; p1 switches to low
-- and stabs at contact+11 (guaranteed against all 8 escapes; window +5..+27).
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
  C.duel2(20, { pre1 = "up" }); local blob = lab.save()
  local r = C.trial(60, C.sched({ { 1, 1, "attack" } }), "up")
  local c = r.fs0
  if not c then lab.note("RESULT s2_selfoff_lowpunish FAILS (no offbalance: " .. C.oc(r) .. ")"); return end
  local killed, det = 0, {}
  for _, E in ipairs({ "pas", "H", "M", "L", "jb", "sa", "du", "wb" }) do
    lab.load(blob)
    local n = c + 11
    local e = esc(E)
    local in0 = function(t) if t == 1 then return "attack" end; if E == "pas" or t <= c then return "" end; return e(t) end
    local in1 = C.sched({ { 1, n - 5, "up" }, { n - 4, 300, "down" }, { n, n, "down+attack" } })
    local rr = C.trial(200, in0, in1)
    if rr.d0 and not rr.d1 then killed = killed + 1 end
    det[#det + 1] = E .. "=" .. C.oc(rr)
  end
  lab.note(("RESULT s2_selfoff_lowpunish %s (offbalance t%d, %d/8 killed: %s)"):format(killed == 8 and "WORKS" or "FAILS", c, killed, table.concat(det, " ")))
end
