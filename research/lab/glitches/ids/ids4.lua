return { map = 4, run = function(lab)
  local ffi = require("ffi")
  local mct = ffi.cast("uint8_t*(__cdecl*)(float,float)", 0x434b30)
  local W = lab.peek(0x54A200, 0, "i32"); local H = lab.peek(0x54A204, 0, "i32")
  lab.note(("MAP 4 px %dx%d aroom %d karate=%d"):format(W, H, lab.active_room(), lab.peek(0x55A2F8,0,"i32")))
  for row = 0, H / 16 - 1 do
    local l = {}
    for col = 0, W / 16 - 1 do
      local p = mct(col * 16 + 8, row * 16 + 8)
      l[#l + 1] = p ~= nil and ("%02x"):format(p[0]) or "--"
    end
    lab.note(("ROW %02d %s"):format(row, table.concat(l, "")))
  end
  local p0, p1 = lab.p(0), lab.p(1)
  lab.note(("players %.1f,%.1f %.1f,%.1f"):format(p0.x, p0.y, p1.x, p1.y))
  for _, t in ipairs(lab.things()) do lab.note(("thing s%d ty%d %.1f,%.1f"):format(t.slot, t.type, t.x, t.y)) end
end }
