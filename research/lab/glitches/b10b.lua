-- b10b (MAP=rooms): detail of the quick-revive cell and real throws across the border
return function(lab)
  local C = lab.include("common")
  local n = lab.note
  local function pinfo(i) local p = lab.p(i) return ("p%d %.1f,%.1f %s rm%d sw%s frz%d inv%d"):format(i, p.x, p.y, C.st(lab, i), p.room, tostring(p.sword), lab.peek(i, 0x0D, "u8"), lab.peek(i, 0x7C, "u8")) end
  lab.reset()
  lab.place(0, { x = 1300 }); lab.place(1, { x = 1240 })
  lab.kill(1)
  lab.run(130, nil, nil, { log = false })
  local base = lab.save()
  for _, c in ipairs({ { 1550, 10 }, { 1568, 1 }, { 1550, 11 } }) do
    lab.section(("Q detail x%d at%d"):format(c[1], c[2]))
    lab.load(base)
    lab.place(0, { x = c[1], y = 143.85, facing = 1, vx = 2.0 })
    lab.place(1, { x = c[1] - 20, y = 143.85, facing = 1, vx = 2.0, sword = true })
    lab.run(40, "right", function(t) if t == c[2] then return "right+attack" end if t < c[2] then return "right" end return nil end, { log = false, events = true, globals = true })
    n("after 40: " .. pinfo(0) .. " | " .. pinfo(1) .. " leader " .. tostring(lab.leader()) .. " aroom " .. lab.active_room())
  end
  lab.section("throws")
  local function tt(name, x0, f, inp, T)
    lab.load(base)
    lab.place(0, { x = x0, y = 143.85, facing = f, sword = true }); lab.place(1, { x = f > 0 and 1100 or 1540, y = 143.85, sword = false })
    lab.run(3, nil, nil, { log = false })
    local known, log = {}, {}
    lab.run(T, inp, nil, { log = false, each = function(t, L)
      local now = {}
      for _, th in ipairs(L.things()) do if th.type == 2 then now[th.slot] = th end end
      for sl, th in pairs(now) do if not known[sl] then known[sl] = { x = th.x }; log[#log + 1] = ("t%d new s%d %.0f,%.0f v%.2f"):format(t, sl, th.x, th.y, th.vx) end known[sl].x = th.x end
      for sl, k in pairs(known) do if not now[sl] and not k.gone then k.gone = t; log[#log + 1] = ("t%d s%d gone (last x %.1f) p0 x %.1f rm%d"):format(t, sl, k.x, L.p(0).x, L.p(0).room) end end end })
    n(("%s: %s | %s | %s | aroom %d"):format(name, table.concat(log, "; "), pinfo(0), pinfo(1), lab.active_room()))
  end
  local function rt(dir, run, hold, after) return function(t) if t <= run then return dir elseif t <= run + hold then return dir .. "+attack" end return after end end
  for _, x0 in ipairs({ 1440, 1480, 1520, 1550 }) do
    tt("leader runs right, throws, stops; from " .. x0, x0, 1, rt("right", 6, 16, nil), 80)
    tt("leader runs right, throws, keeps running; from " .. x0, x0, 1, rt("right", 6, 16, "right"), 120)
    tt("leader throws then slides; from " .. x0, x0, 1, function(t) if t <= 6 then return "right" elseif t <= 22 then return "right+attack" elseif t == 23 then return "right+down+jump" end return "down" end, 120)
  end
  tt("leader throws backward from 1110", 1110, -1, rt("left", 6, 16, nil), 80)
end
