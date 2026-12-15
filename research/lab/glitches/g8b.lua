return function(lab)
  local C = lab.include("common")
  local function g() local s, e = lab.countdown() return ("leader=%s aroom=%d end=%d"):format(tostring(lab.leader()), lab.active_room(), e) end
  local function pinfo(i) local p = lab.p(i) return ("p%d x%.1f y%.1f %s rm%d hp%d tmr%d"):format(i, p.x, p.y, C.st(lab, i), p.room, lab.peek(i,0x9A,"i8"), p.respawn) end
  lab.reset()
  lab.place(0, { x = 760 }); lab.place(1, { x = 700 })
  lab.kill(1)
  lab.run(130, nil, nil, { log = false })
  for _, c in ipairs({ {1043, 2}, {1022, 11} }) do
    lab.reset(); lab.place(0, { x = 760 }); lab.place(1, { x = 700 }); lab.kill(1); lab.run(130, nil, nil, { log = false })
    lab.section(("x0 %d at %d"):format(c[1], c[2]))
    lab.place(0, { x = c[1], facing = 1, from_y = 100, vx = 2.0 })
    lab.place(1, { x = c[1] - 20, facing = 1, from_y = 100, vx = 2.0, sword = true })
    lab.run(40, "right", function(t) if t == c[2] then return "right+attack" end if t < c[2] then return "right" end return nil end, { events = true, log = false, each = function(t, L) if t < 25 then L.note(t .. " " .. g() .. " | " .. pinfo(0) .. " | " .. pinfo(1)) end end })
    lab.run(260, nil, nil, { log = false })
    lab.note("t300 " .. g() .. " | " .. pinfo(0) .. " | " .. pinfo(1))
  end
end
