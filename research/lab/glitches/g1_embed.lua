return function(lab)
  local C = lab.include("common")
  local function trial(label, x, y, ticks, in0)
    lab.reset()
    lab.place(1, { x = 700, facing = -1 })
    lab.place(0, { x = x, y = y, vx = 0, vy = 0, facing = 1 })
    local tr = C.trace(lab, ticks or 60, in0, nil, 0)
    local emb, firstfree = 0, nil
    for t, s in ipairs(tr) do if s.solid then emb = emb + 1 elseif not firstfree then firstfree = t end end
    local path = {}
    for _, t in ipairs({1,2,3,4,6,8,12,20}) do local s = tr[t]; path[#path+1] = ("%d:%.1f,%.1f%s"):format(t, s.x, s.y, s.solid and "*" or "") end
    local L = tr[#tr]
    local dt = nil
    for t, s in ipairs(tr) do if s.dead then dt = t break end end
    lab.note(("%-10s start %.1f,%.1f solid=%s | embedded %d ticks firstfree %s | %s | end %.2f,%.2f st=%s dead=%s"):format(
      label, x, y, tostring(lab.solid(x, y)), emb, tostring(firstfree), table.concat(path, " "), L.x, L.y, L.st, tostring(dt)))
  end
  lab.section("floor x=792")
  for _, y in ipairs({144.2, 145, 146, 148, 150, 152, 154, 156, 158, 159.9, 160.5, 164, 168, 172, 176, 180, 184, 188, 191.5}) do trial("floor", 792, y) end
  lab.section("ceiling x=792")
  for _, y in ipairs({0.5, 4, 8, 12, 16, 20, 24, 28, 31.5}) do trial("ceil", 792, y) end
  lab.section("block col5 x608-624 y128-144")
  for _, x in ipairs({608.2, 610, 612, 614, 616, 618, 620, 622, 623.8}) do
    for _, y in ipairs({128.5, 136, 143.5}) do trial("block", x, y) end
  end
  lab.section("left wall x528-560 y112-144")
  for _, x in ipairs({537, 540, 544, 548, 552, 556, 559.5}) do
    for _, y in ipairs({112.5, 120, 128, 136, 143.5}) do trial("lwall", x, y) end
  end
  lab.section("platform x928-976 y80-96")
  for _, x in ipairs({928.5, 932, 940, 952, 964, 972, 975.5}) do
    for _, y in ipairs({80.5, 84, 88, 92, 95.5}) do trial("plat", x, y) end
  end
  lab.section("held inputs while embedded in floor y=150")
  for _, inp in ipairs({"right", "left", "jump", "down", "up", "right+jump", "attack", "down+jump"}) do trial("fl150 " .. inp, 792, 150, 60, inp) end
  lab.section("held inputs embedded in block 616,136")
  for _, inp in ipairs({"right", "left", "jump", "down", "up", "right+jump", "left+jump"}) do trial("blk " .. inp, 616, 136, 60, inp) end
end
