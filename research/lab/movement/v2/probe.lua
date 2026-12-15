return function(lab)
  local g = mod.game
  lab.note("leader " .. tostring(lab.leader()) .. " aroom " .. tostring(lab.active_room()))
  local p0, p1 = lab.p(0), lab.p(1)
  lab.note(("p0 x%.2f y%.2f sw%s room%s  p1 x%.2f room%s"):format(p0.x,p0.y,tostring(p0.sword),tostring(p0.room),p1.x,tostring(p1.room)))
  for _, rc in ipairs({{16,5},{16,9},{0,0},{20,5}}) do
    local ok, t = pcall(g.room_tile, rc[1], rc[2])
    if ok and t then lab.note(("tile c%d r%d: id=%s frame=%s arg=%s room=%s"):format(rc[1],rc[2],tostring(t.id),tostring(t.frame),tostring(t.arg),tostring(t.room_index)))
    else lab.note("room_tile err " .. tostring(t)) end
  end
  for _, rm in ipairs({0,1,2}) do
    local ok, rt = pcall(g.room_tiles, rm)
    if ok and rt then
      local ids = {}
      for k = 1, rt.w do ids[#ids+1] = tostring(rt.ids[5*rt.w + k]) end
      lab.note("room " .. rm .. " w" .. rt.w .. " row5: " .. table.concat(ids, ","))
    end
  end
  local s = lab.spots
  if s then for k, v in pairs(s) do lab.note("spot " .. k .. " " .. tostring(v)) end end
end
