-- t08 pit funnel (ENV=pits): a leader standing anywhere from x=816 to 880 (before the 6-wide pit at 880..976) makes the opponent
-- appear at x=984 (first floor after the pit) for every seed.
return function(lab)
  local E = lab.include("camp")(lab)
  local ok = true
  local parts = {}
  for _, L in ipairs({ 816, 832, 848, 864 }) do
    local h = {}
    for s = 1, 30 do
      local r = E.trial({ lx = L, cface = 1, seed = s * 7777 + 1, cpol = function() return nil end, maxr = 1 })
      h[#h + 1] = r.spot
      if r.spot ~= 984 then ok = false end
    end
    parts[#parts + 1] = ("L=%d first spots %s,%s,%s"):format(L, tostring(h[1]), tostring(h[2]), tostring(h[3]))
  end
  lab.note("t08 " .. table.concat(parts, "; ") .. " -> " .. (ok and "WORKS" or "FAILED"))
end
