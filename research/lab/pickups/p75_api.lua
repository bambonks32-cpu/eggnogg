-- session 2, part F: official API for swords, respawn in the same room, room changes (MAP=maps/rooms9 or rooms9k)
return function(lab)
  local C = lab.include("common")
  local F = C.F
  C.reset(lab)
  local S0 = lab.save()
  local function swl()
    local l = {}
    for _, th in ipairs(lab.things()) do if th.type == 2 then
      local r = C.sread(lab, th.ptr)
      l[#l + 1] = F("s%d(%.0f,%.0f r%d lie%d cd%d)", th.slot, r.x, r.y, th.room or -1, r.lie, r.cd)
    end end
    return #l .. ": " .. table.concat(l, " ")
  end
  local function pl(i) local p = lab.p(i); return F("P%d x%.0f sw%s st%d room%s dead%s", i, p.x, tostring(p.sword), p.state, tostring(p.room), tostring(p.dead)) end
  lab.section("start")
  lab.note("map mode check: " .. pl(0) .. " | " .. pl(1) .. " | swords " .. swl() .. " | active room " .. tostring(lab.active_room()))

  -- 1. sword_snapshot structure
  lab.section("api")
  local ok, snap = pcall(mod.game.sword_snapshot)
  if ok then
    local keys = {}
    for k, v in pairs(snap) do keys[#keys + 1] = k .. "=" .. tostring(v) end
    lab.note("sword_snapshot: " .. table.concat(keys, " "))
    if snap.swords and snap.swords[1] then
      local f = {}
      for k, v in pairs(snap.swords[1]) do f[#f + 1] = k .. "=" .. (type(v) == "string" and ("str" .. #v) or tostring(v)) end
      table.sort(f)
      lab.note("sword entry fields: " .. table.concat(f, " "))
    end
  else lab.note("sword_snapshot error " .. tostring(snap)) end

  -- 1a. disarm P0 through the API, then press attack: punch or stab?
  lab.load(S0)
  local s = mod.game.sword_snapshot()
  s.p0_has_sword = false
  local r1, r2 = mod.game.apply_sword_snapshot(s)
  lab.run(2, nil, nil, { log = false })
  lab.note(F("apply p0_has_sword=false -> returned %s %s; P0 sword now %s; things %s", tostring(r1), tostring(r2), tostring(lab.p(0).sword), swl()))
  lab.place(1, { x = lab.p(0).x + 30, sword = true }); C.q(lab, 5)
  lab.run(20, { { 1, 1, "attack" } }, nil, { log = false })
  lab.note("after API disarm, attack tap -> state seen " .. C.sname(lab, 0) .. " P1 dead " .. tostring(lab.p(1).dead))
  -- 1b. arm an unarmed P0 through the API
  lab.load(S0)
  lab.place(0, { x = 1200, sword = false }); C.q(lab, 5)
  s = mod.game.sword_snapshot(); s.p0_has_sword = true
  mod.game.apply_sword_snapshot(s)
  lab.run(2, nil, nil, { log = false })
  lab.place(1, { x = 1240, sword = false, facing = -1 }); C.q(lab, 3)
  lab.run(30, { { 1, 1, "attack" } }, nil, { log = false })
  lab.note(F("API arm: P0 sword %s, attack -> %s, P1 dead %s (things %s)", tostring(lab.p(0).sword), C.sname(lab, 0), tostring(lab.p(1).dead), swl()))
  -- 1c. move an existing lying sword
  lab.load(S0)
  s = mod.game.sword_snapshot()
  if s.swords[1] then
    local sl = s.swords[1].slot
    s.swords[1].x = 1300; s.swords[1].prev_x = 1300
    mod.game.apply_sword_snapshot(s)
    lab.run(30, nil, nil, { log = false })
    lab.note("moved sword slot " .. tostring(sl) .. " to x 1300: " .. swl())
    -- can it be picked there?
    lab.place(0, { x = 1296, sword = false }); C.q(lab, 12)
    lab.run(3, { { 1, 3, "down" }, { 1, 1, "jump" } }, nil, { log = false })
    lab.note("duck at 1296 next to the moved sword: armed " .. tostring(lab.p(0).sword))
  end
  -- 1d. clone a sword into a free slot (copy every field incl. blobs), and a minimal one (slot, x, y only)
  for _, mode in ipairs({ "clone", "minimal", "clone_flying" }) do
    lab.load(S0)
    s = mod.game.sword_snapshot()
    local used = {}
    for _, th in ipairs(lab.things()) do used[th.slot] = true end
    local free
    for k = 3, 15 do if not used[k] then free = k; break end end
    local e
    if mode == "minimal" then e = { slot = free, x = 1320, y = 140, prev_x = 1320, prev_y = 140, vx = 0, vy = 0 }
    else
      e = {}
      for k, v in pairs(s.swords[1]) do e[k] = v end
      e.slot = free; e.x = 1320; e.prev_x = 1320
      if mode == "clone_flying" then e.y = 130; e.prev_y = 130; e.vx = -3; e.vy = -1 end
    end
    s.swords[#s.swords + 1] = e
    local ok2, err = pcall(mod.game.apply_sword_snapshot, s)
    lab.run(40, nil, nil, { log = false })
    lab.note(F("%s sword in slot %s: apply ok %s %s -> %s", mode, tostring(free), tostring(ok2), tostring(err), swl()))
    lab.place(0, { x = 1316, sword = false }); C.q(lab, 12)
    lab.run(3, { { 1, 3, "down" }, { 1, 1, "jump" } }, nil, { log = false })
    lab.note(F("   duck next to it: armed %s; swords now %s", tostring(lab.p(0).sword), swl()))
  end
  -- 1e. a clone thrown at P1: does it kill?
  lab.load(S0)
  s = mod.game.sword_snapshot()
  do
    local used = {}
    for _, th in ipairs(lab.things()) do used[th.slot] = true end
    local free; for k = 3, 15 do if not used[k] then free = k; break end end
    local e = {}; for k, v in pairs(s.swords[1]) do e[k] = v end
    local p1 = lab.p(1)
    e.slot = free; e.x = p1.x - 40; e.prev_x = e.x; e.y = p1.y - 2; e.prev_y = e.y; e.vx = 4; e.vy = -0.5
    s.swords[#s.swords + 1] = e
    lab.place(0, { x = 1100 }); C.q(lab, 2)
    s = s -- (P0 moved after the snapshot: has_sword flags are unchanged)
    mod.game.apply_sword_snapshot(s)
    lab.run(40, nil, nil, { log = false })
    lab.note("clone launched at P1 at 4 px/tick: P1 dead " .. tostring(lab.p(1).dead) .. " swords " .. swl())
  end
  -- 1f. snapshot() field names that mention swords
  local sn = mod.game.snapshot(0, false)
  local f = {}
  for k, v in pairs(sn) do if type(v) ~= "table" then f[#f + 1] = k end end
  table.sort(f)
  lab.note("snapshot() scalar fields: " .. table.concat(f, " "))
  if sn.player then local g = {} for k, v in pairs(sn.player) do g[#g + 1] = k end table.sort(g); lab.note("snapshot().player fields: " .. table.concat(g, " ")) end

  -- 2. death and respawn in the same room: what happens to the room's swords?
  lab.section("respawn same room")
  lab.load(S0)
  lab.note("before: " .. swl())
  -- P0 drops its sword on a death; P1 takes a * sword? (P1 armed: cannot). Kill P0 three times, list swords after each respawn
  for k = 1, 3 do
    lab.kill(0)
    lab.run(125, nil, nil, { log = false })
    lab.note(F("after kill %d of P0 + 125 ticks: %s | %s", k, pl(0), swl()))
  end
  -- unarmed P0 takes a * sword, dies: does the * tile give a new one?
  lab.load(S0)
  local sx = 1128
  lab.place(0, { x = sx - 4, sword = false }); C.q(lab, 12)
  lab.run(3, { { 1, 3, "down" }, { 1, 1, "jump" } }, nil, { log = false })
  lab.note("P0 took the * sword at 1128: armed " .. tostring(lab.p(0).sword) .. " swords " .. swl())
  lab.kill(0); lab.run(130, nil, nil, { log = false })
  lab.note("P0 died and respawned: " .. pl(0) .. " swords " .. swl())
  lab.kill(1); lab.run(130, nil, nil, { log = false })
  lab.note("P1 died and respawned: " .. pl(1) .. " swords " .. swl())

  -- 3. room change: P1 dead, P0 runs right out of the centre room
  lab.section("room change")
  lab.load(S0)
  lab.kill(1)
  lab.run(2, nil, nil, { log = false })
  local cross
  lab.run(400, "right", nil, { log = false, events = "quiet", each = function(t, lab)
    if not cross and lab.active_room() ~= nil and lab.p(0).x >= 1584 then cross = t end
  end, stop = function(t, lab) return cross and t > cross + 60 end })
  lab.note(F("P0 crossed at %s: active room %s leader %s | %s | %s | swords %s", tostring(cross), tostring(lab.active_room()), tostring(lab.leader()), pl(0), pl(1), swl()))
  -- 3b. unarmed leader: does it get a sword in the next room?
  lab.load(S0)
  lab.kill(1)
  lab.place(0, { x = 1500, sword = false }); C.q(lab, 3)
  cross = nil
  lab.run(400, "right", nil, { log = false, each = function(t, lab)
    if not cross and lab.p(0).x >= 1584 then cross = t end
  end, stop = function(t, lab) return cross and t > cross + 60 end })
  lab.note(F("UNARMED leader crossed at %s: %s | %s | swords %s", tostring(cross), pl(0), pl(1), swl()))
  -- 3c. armed leader drops its sword (thrown) just before the edge, enters, and the room behind: are lying swords kept?
  lab.load(S0)
  lab.kill(1)
  lab.place(0, { x = 1520, sword = false }); C.q(lab, 3)
  C.lying(lab, 1560)
  cross = nil
  lab.run(300, "right", nil, { log = false, each = function(t, lab) if not cross and lab.p(0).x >= 1584 then cross = t end end,
    stop = function(t, lab) return cross and t > cross + 40 end })
  lab.note(F("leader ran over a lying sword at 1560 (no pickup) into the next room: %s | swords %s", pl(0), swl()))
  -- 3d. go on to the next room, then let P1 become leader and come back to the centre: refill?
  lab.load(S0)
  -- P0 takes nothing; P1 dead; P0 crosses into mid (room 3), then P0 is killed; P1 respawns; P1 runs left back into the centre
  lab.kill(1)
  cross = nil
  lab.run(400, "right", nil, { log = false, each = function(t, lab) if not cross and lab.p(0).x >= 1584 then cross = t end end,
    stop = function(t, lab) return cross and t > cross + 50 end })
  lab.note("in mid room: " .. pl(0) .. " | " .. pl(1) .. " | aroom " .. tostring(lab.active_room()) .. " swords " .. swl())
  -- remove the centre swords to see if they come back
  local removed = 0
  for _, th in ipairs(lab.things()) do if th.type == 2 and th.x < 1584 then lab.poke(th.ptr, 0, "u8", 0); removed = removed + 1 end end
  lab.kill(0)
  lab.run(130, nil, nil, { log = false })
  lab.note("removed " .. removed .. " centre swords, killed P0, +130: " .. pl(0) .. " | " .. pl(1) .. " | aroom " .. tostring(lab.active_room()) .. " leader " .. tostring(lab.leader()) .. " swords " .. swl())
  local back
  lab.run(600, nil, "left", { log = false, each = function(t, lab) if not back and lab.p(1).x < 1584 then back = t end end,
    stop = function(t, lab) return back and t > back + 40 end })
  lab.note(F("P1 ran left, crossed back at %s: %s | %s | aroom %s leader %s | swords %s", tostring(back), pl(0), pl(1), tostring(lab.active_room()), tostring(lab.leader()), swl()))
end
