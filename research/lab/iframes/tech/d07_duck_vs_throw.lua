-- MAP: geo_flat
-- Duck vs a flat running throw: an unarmed ducker survives the throw that kills the same player standing
-- (attack held from about 64 px).
return function(lab)
  local function go(duck)
    lab.reset(); H.put(lab, 1, 1500, -1, false); H.put(lab, 0, 1376, 1, true)
    lab.run(22, nil, duck and { { 10, 10, "down+jump" }, { 10, 99, "down" } } or nil, { log = false })
    local dead
    lab.run(150, function(t) local s = t <= 46 and "right" or nil; if t >= 30 and t <= 50 then s = (s and s .. "+" or "") .. "attack" end return s end,
      duck and "down" or nil, { log = false, each = function(t) if lab.p(1).dead then dead = dead or t end end })
    return dead
  end
  local a, b = go(true), go(false)
  H.res(lab, a == nil and b ~= nil, ("ducker dead on %s, stander dead on %s"):format(tostring(a), tostring(b)))
end
