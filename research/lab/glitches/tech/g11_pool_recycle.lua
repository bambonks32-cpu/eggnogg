-- G11 demo (ENV=flat): fill the thing pool with 13 loose swords, spawn one more -> the oldest-created sword is deleted
-- (its slot reused) instead of the new sword failing.
return function(lab)
  local C = lab.include("common2")
  lab.reset()
  local first = lab.spawn_sword(574, 120, 0, 0, 0)
  for i = 2, 13 do lab.spawn_sword(560 + 14 * i, 120, 0, 0, 0) end
  lab.run(30, nil, nil, { log = false })
  local function swords() local n, s = 0, {} for _, t in ipairs(lab.things()) do if t.type == 2 then n = n + 1; s[t.slot] = t end end return n, s end
  local n0, s0 = swords()
  local oldest
  for sl, t in pairs(s0) do if math.abs(t.x - 574) < 2 then oldest = sl end end
  lab.spawn_sword(900, 120, 0, 0, 0)
  lab.run(2, nil, nil, { log = false })
  local n1, s1 = swords()
  local newAtOld = oldest and s1[oldest] and math.abs(s1[oldest].x - 900) < 3
  lab.note(("swords before %d (oldest in slot %s, used slots %d), after %d; oldest slot now holds the new sword: %s"):format(n0, tostring(oldest), C.slots(lab), n1, tostring(newAtOld)))
  lab.note(("RESULT %s"):format((n0 == 13 and n1 == 13 and newAtOld) and "WORKS" or "FAILS"))
end
