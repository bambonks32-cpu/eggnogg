-- ENV=ledges: running throw (attack held) and fleche (tap) started d px before the pit5 edge (x 720, running left)
return function(lab)
  local C = lab.include("common"); C.init(lab)
  local edge = 720
  for _, mode in ipairs({ "hold", "tap" }) do
    local parts = {}
    for d = -10, 90, 5 do
      lab.reset()
      lab.place(0, { x = edge + 120, facing = -1, sword = true }); lab.place(1, { x = 1000, facing = -1, sword = true })
      lab.run(10, nil, nil, { log = false })
      local n = 0
      lab.run(200, "left", nil, { log = false, stop = function() return lab.peek(0, 0x24, "f32") <= edge + d end })
      local path, last, rel, x0 = {}, nil, nil, lab.peek(0, 0x24, "f32")
      lab.run(70, function(t) if mode == "hold" then return t <= 20 and "left+attack" or "left" end
          return t == 1 and "left+attack" or "left" end, nil, { log = false, each = function(t)
        local l = C.let(0); if l ~= last then path[#path + 1] = l .. t; last = l end
        if not rel and lab.peek(0, 0x11, "u8") ~= 0 then rel = t end
      end })
      parts[#parts + 1] = ("d%d:%s rel=%s"):format(d, table.concat(path, ">"), tostring(rel))
    end
    lab.note("TL " .. mode .. " | " .. table.concat(parts, " | "))
  end
end
