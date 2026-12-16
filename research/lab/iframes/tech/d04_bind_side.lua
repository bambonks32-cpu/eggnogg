-- MAP: geo_flat
-- Bind side: in a high-vs-low bind (gap 16) a high stab from the LEFT player offbalances the opponent
-- (here at x 1300); the same stab from the right player is only blocked.
return function(lab)
  local function go(side)
    lab.reset()
    local f = side == "L" and 1 or -1
    H.put(lab, 0, 1300, f, true); H.put(lab, 1, 1300 + 16 * f, -f, true)
    lab.run(22, "up", "down", { log = false })
    local stun
    lab.run(40, function(t) return t == 1 and "up+attack" or "up" end, "down", { log = false, each = function(t) if H.st(lab, 1) == 0x427ca0 then stun = stun or t end end })
    return stun
  end
  local l, r = go("L"), go("R")
  H.res(lab, l ~= nil and r == nil, ("left attacker: victim stunned at %s; right attacker: %s"):format(tostring(l), tostring(r)))
end
