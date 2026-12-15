return function(lab)
  local C = lab.include("common")
  local function pinfo(i) local p = lab.p(i) return ("p%d x%.1f y%.1f vx%.2f vy%.2f %s rm%d inv%d frz%d tmr%d"):format(i, p.x, p.y, p.vx, p.vy, C.st(lab, i), p.room, lab.peek(i,0x7C,"u8"), lab.peek(i,0x0D,"u8"), p.respawn) end
  local function g() local s, e = lab.countdown() return ("leader=%s aroom=%d end=%d"):format(tostring(lab.leader()), lab.active_room(), e) end
  lab.reset()
  lab.place(0, { x = 1040, from_y = 100 }); lab.place(1, { x = 700 })
  lab.kill(1)
  lab.run(200, "right", nil, { log = false, stop = function(t, L) return L.active_room() == 2 end })
  lab.run(25, "right", nil, { log = false })
  lab.note("entered end room: " .. g() .. " | " .. pinfo(0) .. " | " .. pinfo(1))
  lab.run(5, "right", nil, { log = false })
  lab.note("+5: " .. g() .. " | " .. pinfo(0) .. " | " .. pinfo(1))
  local base = lab.save()
  for _, wait in ipairs({ 0, 30 }) do
    lab.load(base)
    lab.run(wait, nil, nil, { log = false })
    lab.section("leader dies in end room after " .. wait)
    lab.kill(0)
    lab.run(200, nil, "left", { events = true, log = false, each = function(t, L) if t <= 3 or t % 20 == 0 then L.note(t .. ": " .. g() .. " | " .. pinfo(0) .. " | " .. pinfo(1)) end end })
  end
  -- natural: the end room mine. right outer room mirrored? find mines: scan for tile 'm' using solid? walk right holding until death
  lab.load(base)
  lab.section("leader walks on through the end room")
  lab.run(400, "right", nil, { events = true, log = false, each = function(t, L) if t % 25 == 0 then L.note(t .. ": " .. g() .. " | " .. pinfo(0) .. " | " .. pinfo(1)) end end })
end
