-- t11 two-spot throw camp (ENV=flat): camper P0 standing at 752 (boundary). On the appearance tick hold right; from +6 hold
-- right+attack for 19 ticks (a running throw). A passive armed victim dies at either spot (824 or 840) at about +32..36.
return function(lab)
  local E = lab.include("camp")(lab)
  local ok = true
  for _, x in ipairs({ 824, 840 }) do
    local r = E.trial({ lx = 752, cface = 1, seed = E.seeds_for(752, x, 1)[1],
      cpol = function(r) if r >= 6 and r <= 24 then return "right+attack" end return "right" end, vpol = function() return nil end, maxr = 70 })
    lab.note(("t11 spot %s: victim died at +%s camper died %s"):format(tostring(r.spot), tostring(r.kill), tostring(r.cdead)))
    if not r.kill or r.cdead then ok = false end
  end
  lab.note("t11 throw camp " .. (ok and "WORKS" or "FAILED"))
end
