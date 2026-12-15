-- s09b: which draw decides top/bottom in a column with two surfaces (arena platform cols 25-27, y 64 vs 128)
return function(lab)
  local E = lab.include("camp")(lab)
  lab.reset(); lab.kill(1); lab.run(118, nil, nil, { log = false })
  local b = lab.save()
  for _, L in ipairs({ 864, 880 }) do
    for i = 1, 300 do
      local seed = (i * 2246822519 + 3266489917) % 4294967296
      lab.load(b)
      lab.place(0, { x = L, facing = 1 })
      lab.run(1, nil, nil, { log = false })
      E.setseed(seed)
      lab.run(1, nil, nil, { log = false })
      local p = lab.p(1)
      lab.note(("DIR L=%d seed=%u x=%.0f y=%.0f after=%u"):format(L, seed, p.x, p.y, E.getseed()))
    end
  end
  -- P1 leader too
  lab.reset(); lab.kill(0); lab.run(118, nil, nil, { log = false })
  b = lab.save()
  for i = 1, 200 do
    local seed = (i * 2246822519 + 3266489917) % 4294967296
    lab.load(b)
    lab.place(1, { x = 1040, facing = -1 })
    lab.run(1, nil, nil, { log = false })
    E.setseed(seed)
    lab.run(1, nil, nil, { log = false })
    local p = lab.p(0)
    lab.note(("DIRP1 L=1040 seed=%u x=%.0f y=%.0f after=%u"):format(seed, p.x, p.y, E.getseed()))
  end
end
