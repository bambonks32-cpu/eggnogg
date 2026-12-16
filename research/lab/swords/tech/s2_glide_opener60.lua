-- s2 glide-stab opener at gap 60: hold toward 14 ticks with the height held from t1, release toward and attack on t15.
-- Kills on t23; the stab is visible only 7 ticks before the hit.
return function(lab)
  local C = lab.include("s2c"); C.setup(lab)
  local ok = true; local det = {}
  for _, c in ipairs({ { "down", "up" }, { "up", "down" }, { "up", "" }, { "down", "" } }) do
    C.duel2(60)
    local r = C.trial(60, C.sched({ { 1, 14, "right" }, { 1, 99, c[1] }, { 15, 15, "attack" } }), c[2])
    det[#det + 1] = (c[1] == "up" and "H" or "L") .. "vs" .. (c[2] == "up" and "H" or c[2] == "down" and "L" or "M") .. "=" .. C.oc(r)
    if not (r.d1 and not r.d0 and r.d1 <= 25) then ok = false end
  end
  lab.note(("RESULT s2_glide_opener60 %s (%s)"):format(ok and "WORKS" or "FAILS", table.concat(det, " ")))
end
