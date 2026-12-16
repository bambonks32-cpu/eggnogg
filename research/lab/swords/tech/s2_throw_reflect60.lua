-- s2 throw reflect: p0 runs and throws flat from gap 60 (right held t1-17, attack t2-18). p1 holds up from k-4 and stabs at k:
-- the sword bounces back and kills the thrower for most k in 2..11. Mid or low stab: p1 dies.
local function thr() return { { 1, 17, "right" }, { 2, 18, "attack" } } end
return function(lab)
  local C = lab.include("s2c"); C.setup(lab)
  local kills, det = 0, {}
  for k = 2, 11 do
    C.duel2(60, { x0 = 600 })
    local r = C.trial(160, C.sched(thr()), C.sched({ { math.max(1, k - 4), 300, "up" }, { k, k, "attack" } }), { tail = 2 })
    if r.d0 and not r.d1 then kills = kills + 1 end
    det[#det + 1] = k .. ":" .. C.oc(r)
  end
  C.duel2(60, { x0 = 600 }); local m = C.trial(160, C.sched(thr()), C.sched({ { 6, 6, "attack" } }), { tail = 2 })
  lab.note(("RESULT s2_throw_reflect60 %s (high stab k2-11 kills thrower %d/10: %s; mid stab k6 = %s)"):format((kills >= 7 and m.d1) and "WORKS" or "FAILS",
    kills, table.concat(det, " "), C.oc(m)))
end
