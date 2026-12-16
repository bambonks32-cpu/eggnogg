-- b10 (MAP=spawns/maps/rooms, 5 flat rooms, centre x 1056..1584): kills on the crossing tick into a NORMAL room; real throws across borders
return function(lab)
  local C = lab.include("common")
  local n = lab.note
  local EDGE = 1584
  local function pinfo(i) local p = lab.p(i) return ("p%d %.1f,%.1f %s rm%d frz%d inv%d"):format(i, p.x, p.y, C.st(lab, i), p.room, lab.peek(i, 0x0D, "u8"), lab.peek(i, 0x7C, "u8")) end
  -- setup: p0 leader (kill p1), wait for respawn
  lab.reset()
  lab.place(0, { x = 1300 }); lab.place(1, { x = 1240 })
  lab.kill(1)
  lab.run(130, nil, nil, { log = false })
  n("setup leader " .. tostring(lab.leader()) .. " | " .. pinfo(0) .. " | " .. pinfo(1))
  local base = lab.save()
  lab.section("S1 stab from behind as the leader crosses into room 3 (normal)")
  local rows, cols = lab.range(1550, 1574, 3), lab.range(1, 14, 1)
  local detail = {}
  lab.table("P0 start x vs P1 attack tick: died-room/leader/aroom/P0-back-delay", rows, cols, function(x0, at)
    lab.load(base)
    lab.place(0, { x = x0, y = 143.85, facing = 1, vx = 2.0 })
    lab.place(1, { x = x0 - 20, y = 143.85, facing = 1, vx = 2.0, sword = true })
    local dt, droom, back, cross
    lab.run(300, "right", function(t) if t == at then return "right+attack" end if t < at then return "right" end return nil end, { log = false,
      each = function(t, L) local p = L.p(0)
        if not cross and p.room == 3 then cross = t end
        if not dt and p.dead then dt = t; droom = p.room end
        if dt and not back and not p.dead then back = t - dt end end })
    local cell = dt and ("d%d/L%s/a%d/%s c%s-%d"):format(droom, tostring(lab.leader()), lab.active_room(), back and tostring(back) or "-", tostring(cross), dt) or ("-/a%d c%s"):format(lab.active_room(), tostring(cross))
    if dt and (back and back < 100 or (cross and math.abs(cross - dt) <= 2)) then detail[#detail + 1] = ("x%d at%d: %s | %s | %s"):format(x0, at, cell, pinfo(0), pinfo(1)) end
    return dt and ("d%d%s%s"):format(droom, tostring(lab.leader()), back and (back < 100 and "Q" or "") or "?") or "-"
  end)
  for _, d in ipairs(detail) do n(d) end
  lab.section("S2 real throws toward borders")
  local function throwtest(name, setup, inp, T, who)
    setup()
    local known, log = {}, {}
    local ins = { inp, nil }
    if who == 1 then ins = { nil, inp } end
    lab.run(T or 80, ins[1], ins[2], { log = false, each = function(t, L)
      local now = {}
      for _, th in ipairs(L.things()) do if th.type == 2 then now[th.slot] = th end end
      for sl, th in pairs(now) do if not known[sl] then known[sl] = { x = th.x }; log[#log + 1] = ("t%d new s%d %.0f,%.0f v%.2f"):format(t, sl, th.x, th.y, th.vx) end known[sl].x = th.x end
      for sl, k in pairs(known) do if not now[sl] and not k.gone then k.gone = t; log[#log + 1] = ("t%d s%d gone (last x %.1f)"):format(t, sl, k.x) end end end })
    n(("%s: %s | %s | %s | leader %s aroom %d"):format(name, table.concat(log, "; "), pinfo(0), pinfo(1), tostring(lab.leader()), lab.active_room()))
  end
  local runthrow = function(dir, t0) return function(t) if t < t0 then return dir elseif t <= t0 + 16 then return dir .. "+attack" end end end
  for _, x0 in ipairs({ 1480, 1520, 1550 }) do
    throwtest("leader throws forward from " .. x0, function() lab.load(base); lab.place(0, { x = x0, y = 143.85, facing = 1 }); lab.place(1, { x = 1100, y = 143.85 }) end, runthrow("right", 3), 80)
    throwtest("leader throws then keeps running, from " .. x0, function() lab.load(base); lab.place(0, { x = x0, y = 143.85, facing = 1 }); lab.place(1, { x = 1100, y = 143.85 }) end,
      function(t) if t < 3 then return "right" elseif t <= 19 then return "right+attack" end return "right" end, 120)
  end
  throwtest("leader throws backward toward 1056 from 1110", function() lab.load(base); lab.place(0, { x = 1110, y = 143.85, facing = -1 }); lab.place(1, { x = 1500, y = 143.85 }) end, runthrow("left", 3), 80)
  throwtest("non-leader (no leader) throws right from 1500", function() lab.reset(); lab.place(0, { x = 1500, y = 143.85, facing = 1 }); lab.place(1, { x = 1100, y = 143.85 }) end, runthrow("right", 3), 80)
  throwtest("non-leader p1 throws right toward the leader exit from 1500", function() lab.load(base); lab.place(1, { x = 1500, y = 143.85, facing = 1, sword = true }); lab.place(0, { x = 1100, y = 143.85, facing = 1 }) end, runthrow("right", 3), 80, 1)
  throwtest("leader p0 throws then slides after it, from 1520", function() lab.load(base); lab.place(0, { x = 1520, y = 143.85, facing = 1 }); lab.place(1, { x = 1100, y = 143.85 }) end,
    function(t) if t < 3 then return "right" elseif t <= 19 then return "right+attack" elseif t == 20 then return "right+down+jump" end return "down" end, 120)
  lab.section("S3 leader suicide/hazard gives the GO (pit made with pokes in room 2)")
  lab.reset()
  C.rbox(2, 20, 22, 9, 11, 20)
  lab.place(0, { x = 1300, y = 143.85 }); lab.place(1, { x = 1200, y = 143.85 })
  lab.run(3, nil, nil, { log = false })
  local ev = C.watch(lab, 200, "right", nil)
  n("p0 walks into a pit (no leader before): " .. C.evs(ev) .. " leader now " .. tostring(lab.leader()))
end
