-- G8 demo, natural (built-in map 1, start room): unarmed leader P0 at x 1800; the victim respawns at 1896 at the end
-- of the row-7 floor; walk to 12 px and punch once -> the invulnerable victim falls into the water and drowns.
return { map = 1, run = function(lab)
  local C = lab.include("common2")
  local P = lab.include("pushlib")
  local got
  for s = 1, 8 do
    local seed = s * 7919 + 13
    local r0 = P.trial(lab, C, { leader = 0, L = 1800, seed = seed, only_spawn = true, lface = 1, vx0 = 1650 })
    if math.abs(r0.sx - 1896) < 1 then
      local r = P.trial(lab, C, { leader = 0, L = 1800, seed = seed, lface = 1, vx0 = 1650, lin = P.once(lab, 0, 1, 12, "punch", 0, 24), T = 150 })
      got = { seed = seed, r0 = r0, r = r }
      break
    end
  end
  if not got then lab.note("RESULT FAILS (no seed gave the 1896 spawn)") return end
  local r = got.r
  local ok = r.vdeath and r.vdeath.y > got.r0.sy + 30 and not r.ldeath
  lab.note(("seed %d spawn %.0f,%.0f victim death %s"):format(got.seed, got.r0.sx, got.r0.sy, r.vdeath and ("t%d y%.0f"):format(r.vdeath.t, r.vdeath.y) or "none"))
  lab.note(("RESULT %s"):format(ok and "WORKS" or "FAILS"))
end }
