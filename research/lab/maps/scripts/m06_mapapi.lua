-- m06: map API calls from map.lua (driven through the P2 command channel), visibility of
-- map-script effects to the mod, determinism, fault behaviour.
return { settle_ticks = 30, run = function(lab)
  local C = lab.include("common")
  local ffi = lab.ffi
  local st = C.state(lab.base)
  lab.note("load-time state: " .. C.fmt_state(st, { "rooms", "room1", "tile_at", "solid_box", "pulses", "tick" }))
  -- timers / random under simulate
  lab.reset() lab.run(300, nil, nil, { log = false })
  st = C.state()
  local r1 = st.rnd
  lab.note(("after 300 ticks: tick=%s pulses=%s rnd=%s"):format(tostring(st.tick), tostring(st.pulses), tostring(st.rnd)))
  lab.reset() lab.run(300, nil, nil, { log = false })
  lab.note(("repeat after reset: rnd=%s (same=%s)"):format(tostring(C.state().rnd), tostring(C.state().rnd == r1)))

  local function after_cmd(n, ticks, label)
    lab.reset()
    C.cmd(lab, n, 1)
    local cmdtick = C.state()
    lab.run(ticks or 3, nil, nil, { log = false, events = true })
    local p0, p1 = lab.p(0), lab.p(1)
    st = C.state()
    lab.note(("cmd %d %s: result=%s | p0 %.1f,%.1f v%.2f,%.2f st%d room%d dead=%s | p1 %s | hp=%d"):format(n, label, tostring(st.cmd_result),
      p0.x, p0.y, p0.vx, p0.vy, p0.state, p0.room, tostring(p0.dead), lab.brief(1), lab.peek(0, 0x9A, "i8")))
  end
  after_cmd(1, 3, "defeat_player(1)")
  after_cmd(2, 1, "set_player_velocity(1,1.5,-4)")
  after_cmd(3, 1, "set_player_position(1,200,100)")
  after_cmd(4, 2, "move_player_to_room(1,1,64,120)")
  lab.note(("  active room after move: %d leader=%s"):format(lab.active_room(), tostring(lab.leader())))
  after_cmd(10, 2, "enable_health 100 + damage 30")
  after_cmd(11, 30, "damage_player(1,100) without enable")
  lab.reset() C.cmd(lab, 10, 1) lab.place(1, { x = 700 }) lab.run(2, nil, nil, { log = false })
  C.cmd(lab, 11, 1) lab.run(30, nil, nil, { log = false })
  lab.note(("enable 100, damage 30 then damage 100: result=%s p0 dead=%s st=%d"):format(tostring(C.state().cmd_result), tostring(lab.p(0).dead), lab.p(0).state))
  after_cmd(12, 2, "entity.remove(door)")
  after_cmd(16, 2, "position p1 into chamber B")
  -- mine trigger in chamber D (mine cell 10,36 -> 168,584)
  lab.reset()
  local before = #lab.things()
  C.cmd(lab, 13, 1)
  lab.run(200, nil, nil, { log = false, events = true })
  lab.note(("cmd 13 trigger_mine_at: result=%s things before %d"):format(tostring(C.state().cmd_result), before))
  -- presentation: hide and tint, screenshots
  lab.reset()
  C.cmd(lab, 5, 1) lab.place(1, { x = 140 }) lab.show(10)
  lab.place(0, { x = 120 }) lab.show(10)
  lab.shot("m06_hidden_p1")
  C.cmd(lab, 14, 1) lab.place(1, { x = 140 }) lab.show(10)
  lab.shot("m06_tinted_p1")
  -- glass reflector and player counter: sword flying left into glass (3..5, 9) -> y=152
  lab.reset()
  lab.spawn_sword(130, 152, -3, -0.2, 1)
  local trace = {}
  lab.run(40, nil, nil, { log = false, each = function(t)
    for _, th in ipairs(lab.things()) do if th.type == 2 and t % 4 == 0 then trace[#trace+1] = ("%d:%.0f/%.2f"):format(t, th.x, th.vx) end end end })
  lab.note("sword into glass: " .. table.concat(trace, " ") .. " glass_s=" .. tostring(C.state().glass_s))
  lab.reset()
  lab.place(0, { x = 72, y = 140, vx = 0, vy = 0 })
  lab.run(30, nil, nil, { log = false })
  lab.note("player falls through glass: glass_p=" .. tostring(C.state().glass_p) .. " pid=" .. tostring(C.state().glass_pid) .. (" p0 y=%.1f"):format(lab.p(0).y))

  -- what the mod sees of a tile sprite change
  local function tile_dump()
    local t = mod.game.room_tile(19, 12)
    local l = {} for k, v in pairs(t or {}) do l[#l+1] = k .. "=" .. tostring(v) end table.sort(l)
    return table.concat(l, " ")
  end
  local function tiles_bytes(blob)
    local w = ffi.cast("const int32_t*", ffi.cast("const uint8_t*", blob) + 200)[0]
    local h = ffi.cast("const int32_t*", ffi.cast("const uint8_t*", blob) + 204)[0]
    local start = 153608 + 2 * 348 + 5568
    return blob:sub(start + 1, start + w * h * 4), w, h
  end
  lab.reset()
  local b0 = lab.save()
  local rt0 = mod.game.room_tiles(0)
  local s0 = mod.game.snapshot(0, true)
  lab.note("before hit: room_tile(19,12) " .. tile_dump())
  lab.spawn_sword(250, 184, 3, 0, 1)
  lab.run(30, nil, nil, { log = false })
  local b1 = lab.save()
  local rt1 = mod.game.room_tiles(0)
  local s1 = mod.game.snapshot(0, true)
  lab.note("after hit: room_tile(19,12) " .. tile_dump() .. " targets=" .. tostring(C.state().targets))
  local diff = 0
  for i = 1, math.min(#rt0.ids, #rt1.ids) do if rt0.ids[i] ~= rt1.ids[i] then diff = diff + 1 end end
  lab.note(("room_tiles ids changed cells: %d (w=%s h=%s n=%d)"):format(diff, tostring(rt0.w), tostring(rt0.h), #rt0.ids))
  local rk = {} for k, v in pairs(rt0) do rk[#rk+1] = k .. ":" .. type(v) end table.sort(rk)
  lab.note("room_tiles fields: " .. table.concat(rk, " "))
  local sk = {} for k, v in pairs(s0) do if type(v) == "table" then sk[#sk+1] = k end end table.sort(sk)
  lab.note("snapshot(0,true) table fields: " .. table.concat(sk, " "))
  local t0, w, h = tiles_bytes(b0)
  local t1 = tiles_bytes(b1)
  local nd = 0
  for i = 1, #t0 do if t0:byte(i) ~= t1:byte(i) then nd = nd + 1 end end
  lab.note(("blob tilemap %dx%d: %d bytes differ after hit"):format(w, h, nd))
  local hd = 0
  for i = 253, 30080 do if b0:byte(i) ~= b1:byte(i) then hd = hd + 1 end end
  lab.note(("blob map-script area bytes differ: %d"):format(hd))
  -- apply_full_state_blob restores map-script state and sprites
  lab.load(b0)
  lab.note("after loading pre-hit blob: targets=" .. tostring(C.state().targets))
  lab.show(5) lab.shot("m06_restored_prehit")

  -- mod -> map through apply_snapshot (official): set leader, move p2 into the command zone
  lab.reset()
  local ok, err = mod.game.apply_snapshot({ enemy_index = 1, enemy = { x = 528 + 16 * 7 + 8, y = 40, prev_x = 528 + 16 * 7 + 8, prev_y = 40, vx = 0, vy = 0 } })
  lab.run(2, nil, nil, { log = false })
  lab.note(("apply_snapshot enemy -> cmd zone: ok=%s err=%s cmd=%s result=%s locked1=%s"):format(tostring(ok), tostring(err), tostring(C.state().cmd), tostring(C.state().cmd_result), tostring(C.state().locked1)))
  lab.reset()
  ok, err = mod.game.apply_snapshot({ leader_index = 0 })
  lab.run(1, nil, nil, { log = false })
  lab.note(("apply_snapshot leader_index=0: ok=%s leader=%s"):format(tostring(ok), tostring(lab.leader())))
  lab.place(0, { x = 1480 })
  lab.run(80, "right", nil, { log = false })
  local p = lab.p(0)
  lab.note(("leader by snapshot walks right (lock1 on): x=%.1f room=%d active=%d p2=%s"):format(p.x, p.room, lab.active_room(), lab.brief(1)))
  lab.reset()
  ok, err = mod.game.apply_snapshot({ player = { has_sword = 0 } })
  lab.run(2, nil, nil, { log = false })
  lab.note(("apply_snapshot player has_sword=0: ok=%s p0 sword=%s map p1sw=%s"):format(tostring(ok), tostring(lab.p(0).sword), tostring(C.state().p1sw)))

  -- fault: cmd 20 calls string.format (removed in the sandbox)
  lab.reset()
  C.cmd(lab, 20, 1)
  local t1s = C.state().tick
  lab.run(20, nil, nil, { log = false })
  lab.note(("after faulting cmd 20: tick %s -> %s, cmd=%s result=%s"):format(tostring(t1s), tostring(C.state().tick), tostring(C.state().cmd), tostring(C.state().cmd_result)))
  lab.spawn_sword(250, 184, 3, 0, 1)
  lab.run(30, nil, nil, { log = false })
  lab.note("target after fault: targets=" .. tostring(C.state().targets))
  lab.reset()
  lab.run(5, nil, nil, { log = false })
  lab.note(("reset after fault: tick=%s (script alive again?)"):format(tostring(C.state().tick)))
end }
