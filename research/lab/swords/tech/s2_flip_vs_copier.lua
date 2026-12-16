-- s2 full flip against a copying defender: p1 copies p0's guard height with 0 ticks delay. Mid->high or mid->low feints are blocked;
-- holding high 6 ticks, switching to low and stabbing 1-2 ticks later kills at gap 40 (and the mirror low->high).
return function(lab)
  local C = lab.include("s2c"); C.setup(lab)
  local function copier(N)
    local hist = {}
    return function(t) hist[t] = C.guard(0); local g = hist[t - N]
      if g and g < -10 then return "up" elseif g and g > 10 then return "down" end; return "" end
  end
  local ok, det = true, {}
  for _, c in ipairs({ { "up", "down", 1 }, { "up", "down", 2 }, { "down", "up", 1 }, { "down", "up", 2 } }) do
    C.duel2(40)
    local r = C.trial(70, C.sched({ { 1, 6, c[1] }, { 7, 99, c[2] }, { 7 + c[3], 7 + c[3], "attack" } }), copier(0))
    det[#det + 1] = c[1] .. ">" .. c[2] .. "+" .. c[3] .. "=" .. C.oc(r)
    if not (r.d1 and not r.d0) then ok = false end
  end
  C.duel2(40); local r = C.trial(70, C.sched({ { 1, 99, "up" }, { 3, 3, "attack" } }), copier(0))
  det[#det + 1] = "M>H+2=" .. C.oc(r); if r.d1 then ok = false end
  lab.note(("RESULT s2_flip_vs_copier %s (%s)"):format(ok and "WORKS" or "FAILS", table.concat(det, " ")))
end
