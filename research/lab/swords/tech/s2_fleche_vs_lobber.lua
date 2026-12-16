-- s2 fleche against a lobbed throw: p0 throws aimed up (U1: up on tick 16) from gap 100; p1 runs toward from k-8 and taps attack at k.
-- The thrower dies at every k (9..80 measured); the lob never comes down on a runner.
local function thr() return { { 1, 17, "right" }, { 2, 18, "attack" }, { 16, 16, "up" } } end
return function(lab)
  local C = lab.include("s2c"); C.setup(lab)
  local kills, det = 0, {}
  for _, k in ipairs({ 9, 20, 30, 40, 50, 60 }) do
    C.duel2(100, { x0 = 600 })
    local r = C.trial(160, C.sched(thr()), C.sched({ { k - 8, 300, "left" }, { k, k, "attack" } }), { tail = 2 })
    if r.d0 and not r.d1 then kills = kills + 1 end
    det[#det + 1] = k .. ":" .. C.oc(r)
  end
  lab.note(("RESULT s2_fleche_vs_lobber %s (%d/6: %s)"):format(kills == 6 and "WORKS" or "FAILS", kills, table.concat(det, " ")))
end
