return { map = 3, run = function(lab)
  lab.note("map selector 3")
  for room = 0, 40 do
    local ok, rt = pcall(mod.game.room_tiles, room)
    if not ok or not rt or not rt.ids then lab.note("room " .. room .. " none") break end
    lab.note(("ROOM %d w=%d h=%d"):format(room, rt.w, rt.h))
    for r = 0, rt.h - 1 do
      local s = {}
      for c = 0, rt.w - 1 do s[#s + 1] = ("%02x"):format(rt.ids[r * rt.w + c + 1] or 0) end
      lab.note(("R%d r%02d %s"):format(room, r, table.concat(s, "")))
    end
  end
  local p0, p1 = lab.p(0), lab.p(1)
  lab.note(("players %.1f,%.1f  %.1f,%.1f room %d"):format(p0.x, p0.y, p1.x, p1.y, lab.active_room()))
  for _, t in ipairs(lab.things()) do lab.note(("thing ty%d at %.1f,%.1f"):format(t.type, t.x, t.y)) end
end }
