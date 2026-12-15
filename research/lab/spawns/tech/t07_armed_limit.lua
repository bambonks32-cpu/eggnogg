-- t07 armed respawn limit (arena, limit 4): an armed camper's 3rd kill brings the victim back unarmed
-- (loose swords + armed players incl. the respawner must be <= 4).
return function(lab)
  lab.reset()
  local res = {}
  for n = 1, 3 do
    lab.kill(1)
    lab.run(121, nil, nil, { log = false })
    res[n] = lab.p(1).sword
  end
  lab.note(("t07 returns armed: %s %s %s -> %s"):format(tostring(res[1]), tostring(res[2]), tostring(res[3]),
    (res[1] and res[2] and not res[3]) and "WORKS" or "FAILED"))
end
