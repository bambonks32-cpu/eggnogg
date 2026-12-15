return function(lab)
  local ffi = lab.ffi
  local mct = ffi.cast("uint8_t* (__cdecl *)(float, float)", 0x434B30)
  local W = lab.peek(0x54A200, 0, "i32"); local H = lab.peek(0x54A204, 0, "i32")
  lab.note(("map px %dx%d, active room %d, rule karate=%d gofix=%d roundany=%d target=%d armedlim=%d"):format(W, H, lab.active_room(),
    lab.peek(0x55A2F8,0,"i32"), lab.peek(0x55A2FC,0,"i32"), lab.peek(0x55A304,0,"i32"), lab.peek(0x55A30C,0,"i32"), lab.peek(0x55A310,0,"i32")))
  local ids = {}
  for row = 0, H / 16 - 1 do
    local line = {}
    for col = 0, W / 16 - 1 do
      local p = mct(col * 16 + 8, row * 16 + 8)
      local ch = " "
      if p ~= nil then
        local id = p[0]
        local info = 0x55AB44 + id * 0x2C
        local solid, deadly = lab.peek(info, 2, "u8"), lab.peek(info, 4, "u8")
        if solid ~= 0 then ch = "@" elseif deadly ~= 0 then ch = "~" elseif id ~= 0 then ch = string.char(97 + (id % 26)) ids[id] = (ids[id] or 0) + 1 end
        if solid ~= 0 and id ~= 1 then ids["s" .. id] = (ids["s" .. id] or 0) + 1 end
        if deadly ~= 0 then ids["d" .. id] = (ids["d" .. id] or 0) + 1 end
      end
      line[#line + 1] = ch
      if col % 33 == 32 then line[#line + 1] = "|" end
    end
    lab.note(("%02d %s"):format(row, table.concat(line)))
  end
  local l = {}
  for k, v in pairs(ids) do l[#l + 1] = tostring(k) .. "=" .. v end
  lab.note("ids " .. table.concat(l, " "))
  local p0, p1 = lab.p(0), lab.p(1)
  lab.note(("players %.1f,%.1f  %.1f,%.1f"):format(p0.x, p0.y, p1.x, p1.y))
  for _, t in ipairs(lab.things()) do lab.note(("thing s%d ty%d %.1f,%.1f"):format(t.slot, t.type, t.x, t.y)) end
end
