-- s2 slide under a flat throw: thrower at gap 100; p1 runs toward from k-6 and slides (down+jump) at k. For k 7..37 nobody dies
-- (the sword passes over); staying still in a mid guard dies (t38).
local function thr() return { { 1, 17, "right" }, { 2, 18, "attack" } } end
return function(lab)
  local C = lab.include("s2c"); C.setup(lab)
  local safe, det = 0, {}
  for _, k in ipairs({ 7, 12, 17, 22, 27, 32, 37 }) do
    C.duel2(100, { x0 = 600 })
    local r = C.trial(160, C.sched(thr()), C.sched({ { k - 6, 300, "left" }, { k, 300, "down" }, { k, k, "jump" } }), { tail = 2 })
    if not r.d1 then safe = safe + 1 end
    det[#det + 1] = k .. ":" .. C.oc(r)
  end
  C.duel2(100, { x0 = 600 }); local m = C.trial(160, C.sched(thr()), nil, { tail = 2 })
  lab.note(("RESULT s2_slide_under_throw %s (survived %d/7: %s; no slide = %s)"):format((safe == 7 and m.d1) and "WORKS" or "FAILS", safe, table.concat(det, " "), C.oc(m)))
end
