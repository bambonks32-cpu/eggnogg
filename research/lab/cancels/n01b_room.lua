-- room entry freeze on MAP=map_rooms (five flat rooms; centre 1056..1584)
return function(lab)
  local C = lab.include("common"); C.init(lab)
  local function trace(n, in0, in1, tag)
    local prev = ""
    lab.run(n, in0, in1, { log = false, each = function(t)
      local s = ("%s%d/%s%d gfrz=%d f0d=%d,%d inv=%d,%d room=%d"):format(C.let(0), lab.peek(0, 0x88, "u8"), C.let(1),
        lab.peek(1, 0x88, "u8"), C.freeze(), lab.peek(0, 0x0D, "u8"), lab.peek(1, 0x0D, "u8"), lab.peek(0, 0x7C, "u8"),
        lab.peek(1, 0x7C, "u8"), lab.active_room())
      if s ~= prev then lab.note(("TR %s t%d %s x0=%.1f x1=%.1f y1=%.1f"):format(tag, t, s, lab.peek(0, 0x24, "f32"),
        lab.peek(1, 0x24, "f32"), lab.peek(1, 0x28, "f32"))); prev = s end
    end })
  end
  ---------------------------------------------------------------- (a) room entry
  local function room_pre(u)
    lab.reset()
    lab.place(0, { x = 1540, facing = 1, sword = true })
    lab.place(1, { x = 1300, facing = 1, sword = not u })
    lab.run(5, nil, nil, { log = false })
    lab.kill(1)
    lab.run(5, nil, nil, { log = false })
  end
  room_pre()
  local r0 = lab.active_room()
  local E = nil
  lab.run(200, "right", nil, { log = false, each = function(t) if not E and lab.active_room() ~= r0 then E = t end end,
    stop = function() return E ~= nil end })
  lab.note(("room entry E=%s (ticks of holding right after setup), leader=%s"):format(tostring(E), tostring(lab.leader())))
  room_pre()
  trace(E + 60, function(t) return t <= E + 3 and "right" or nil end, nil, "room")
  if E then
    local pre = E - 3
    C.S("room_entry_P1", 45, function() room_pre(); lab.run(pre, "right", nil, { log = false }) end,
      nil, function(t) return t <= 6 and 4 or 0 end, { pi = 1, post = 45 })
    C.S("U_room_entry_P1", 45, function() room_pre(true); lab.run(pre, "right", nil, { log = false }) end,
      nil, function(t) return t <= 6 and 4 or 0 end, { pi = 1, post = 45 })
  end
end
