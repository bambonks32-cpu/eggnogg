-- t01 two-spot stance (arena or ENV=flat): P0 leader standing on a tile boundary (x%16==0) -> spawn exactly +72 or +88.
return function(lab)
  local E = lab.include("camp")(lab)
  local seen, ok = {}, true
  for i = 1, 40 do
    lab.reset()
    lab.kill(1)                                   -- P0 becomes leader, P1 back 120 ticks later
    lab.run(118, nil, nil, { log = false })
    lab.place(0, { x = 752, facing = 1 })         -- stand on the boundary 752 = 47*16
    lab.run(1, nil, nil, { log = false })
    E.setseed(i * 2654435761 % 4294967296)
    lab.run(1, nil, nil, { log = false })         -- appearance tick
    local off = lab.p(1).x - 752
    seen[off] = (seen[off] or 0) + 1
    if off ~= 72 and off ~= 88 then ok = false end
  end
  lab.note(("t01 two-spot: offsets +72:%d +88:%d -> %s"):format(seen[72] or 0, seen[88] or 0, ok and "WORKS" or "FAILED"))
end
