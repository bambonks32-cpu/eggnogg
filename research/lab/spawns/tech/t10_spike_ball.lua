-- t10 spike-ball spawn kill (ENV=hazards): leader at x=988 -> the opponent appears at x=1016 beside the spike ball and dies
-- when its invulnerability ends, for every seed tested.
return function(lab)
  local E = lab.include("camp")(lab)
  local n, dead = 0, 0
  local when = {}
  for s = 1, 20 do
    local r = E.trial({ lx = 988, cface = 1, seed = s * 31337 + 3, cpol = function() return nil end, maxr = 40 })
    n = n + 1
    if r.kill then dead = dead + 1; when[#when + 1] = r.kill end
  end
  lab.note(("t10 victims dead %d/%d, death ticks after appearance: %s -> %s"):format(dead, n, table.concat(when, ","), dead == n and "WORKS" or "FAILED"))
end
