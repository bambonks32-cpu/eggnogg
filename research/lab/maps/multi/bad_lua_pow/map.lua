-- trainer_test map.lua: target tiles, spring pad, door (exit lock + entity gate),
-- and a command channel so a mod can exercise the map API by placing player 2.
-- Callbacks may not capture upvalues: helpers are globals, mutable values live in map.state.

map.set_exit_locked(1, true)            -- big <-> small doorway starts locked
map.state.loaded = 1

-- Target: pass-through tile that reacts to swords only.
map.sensor("0", { object_box = "body", objects = { "sword" } })
map.on_enter("0", function(object, tile)
  tile:set_sprite(2, 1000000)
  map.state.targets = (map.state.targets or 0) + 1
  map.state.target_x = tile.x
  map.state.target_y = tile.y
  map.state.target_kind = object.kind
  map.state.target_tick = map.tick()
end)

-- Spring pad (as in v2_symbolic_demo).
map.sensor(">", {
  tile_box = { left = 0, top = 0, right = 1, bottom = 0.375 },
  object_box = { left = -0.375, top = 0, right = 0.375, bottom = 0.375 },
  objects = { "alive_player", "sword" },
  contact_scope = "binding",
})
map.on_enter(">", function(object, tile)
  local vy = -4.0
  if object.kind ~= "player" then vy = -2.8 end
  object.vy = vy
  object:set_velocity_limits({ min_vy = vy }, 8)
  tile:set_sprite(4, 16)
  map.state.springs = (map.state.springs or 0) + 1
  map.state.spring_tick = map.tick()
end)

-- Glass: pass-through tile that reflects swords and counts players.
map.sensor("%", { object_box = "body", objects = { "alive_player", "sword" } })
map.on_enter("%", function(object, tile)
  if object.kind == "sword" then
    object.vx = -object.vx
    map.state.glass_s = (map.state.glass_s or 0) + 1
  else
    map.state.glass_p = (map.state.glass_p or 0) + 1
    map.state.glass_pid = object.id
  end
end)

-- A repeating timer.
map.on_timer("pulse", function()
  map.state.pulses = (map.state.pulses or 0) + 1
end)
map.timer_start("pulse", 60, 120)

-- Room table at load (room_info works during loading).
map.state.rooms = tostring(map.room_count()) .. " start " .. tostring(map.start_room())
map.state.room1 = map.room_info(1).id .. " " .. tostring(map.room_info(1).x) .. "," .. tostring(map.room_info(1).y) .. " " .. tostring(map.room_info(1).width) .. "x" .. tostring(map.room_info(1).height)

function trainer_cmd(cmd)
  local r = "?"
  if cmd == 1 then r = tostring(map.defeat_player(1))
  elseif cmd == 2 then map.set_player_velocity(1, 1.5, -4) r = "vel"
  elseif cmd == 3 then map.set_player_position(1, 200, 100) r = "pos"
  elseif cmd == 4 then map.move_player_to_room(1, 1, 64, 120) r = "room"
  elseif cmd == 5 then map.set_player_presentation(1, { body_visible = false }) r = "hide"
  elseif cmd == 6 then map.reset_player_presentation(1) r = "show"
  elseif cmd == 7 then map.set_exit_locked(1, false) r = "unlock"
  elseif cmd == 8 then map.set_camera_point(240, 160, 2) r = "cam"
  elseif cmd == 9 then map.clear_camera() r = "nocam"
  elseif cmd == 10 then
    map.enable_player_health(1, 100)
    map.damage_player(1, 30)
    local h = map.player_health(1)
    r = "hp " .. tostring(h)
  elseif cmd == 11 then map.damage_player(1, 100) r = "dmg"
  elseif cmd == 12 then
    local d = entity.find("door_a")
    if d then entity.remove(d) r = "door" else r = "nodoor" end
  elseif cmd == 13 then r = tostring(map.trigger_mine_at(168, 584))
  elseif cmd == 14 then map.set_player_presentation(1, { skin_tint = "#ff4040ff", clothing_tint = "#4040ffff" }) r = "tint"
  elseif cmd == 15 then map.set_exit_locked(1, true) r = "lock"
  elseif cmd == 16 then map.set_player_velocity(2, 0, 0) map.set_player_position(1, 760, 250) r = "p1toB"
  elseif cmd == 17 then map.set_exit_locked(2, true) r = "lock2"
  elseif cmd == 18 then map.set_exit_locked(2, false) r = "unlock2"
  elseif cmd == 20 then r = string.format("%d", 1)
  elseif cmd == 21 then map.state.fault_next = true r = "x"
  elseif cmd == 19 then map.set_exit_locked(1, false) map.state.keep_unlocked = true r = "unlock1keep"
  end
  map.state.cmd = cmd
  map.state.cmd_result = r
  map.state.cmd_tick = map.tick()
end

map.on_tick(function()
  map.state.tick = map.tick()
  map.state.rnd = map.random(1000000)
  if not map.state.tile_at then
    map.state.tile_at = tostring(map.tile_at(296, 184)) .. " | " .. tostring(map.tile_at(100, 100)) .. " | " .. tostring(map.tile_at(56, 200)) .. " | " .. tostring(map.tile_at(200, 280))
    map.state.solid_box = tostring(map.solid_box(104, 280, 4, 4)) .. " " .. tostring(map.solid_box(104, 200, 4, 4))
  end
  local ps = map.players()
  map.state.np = #ps
  local p2zone = false
  for i = 1, #ps do
    local p = ps[i]
    local k = "p" .. p.player
    map.state[k .. "x"] = p.x
    map.state[k .. "y"] = p.y
    map.state[k .. "st"] = p.native_state
    map.state[k .. "rm"] = p.room
    map.state[k .. "sw"] = p.has_sword
    local c = 0
    if p.input.attack then c = c + 1 end
    if p.input.jump then c = c + 2 end
    if p.input.right then c = c + 4 end
    if p.input.left then c = c + 8 end
    if p.input.down then c = c + 16 end
    if p.input.up then c = c + 32 end
    map.state[k .. "in"] = c
    if p.respawned then map.state[k .. "resp"] = (map.state[k .. "resp"] or 0) + 1 end
    -- command channel: player 2 placed near the ceiling of chamber B (y < 48),
    -- the command number is the cell column counted from x = 528.
    if p.player == 2 and p.y < 48 and p.x >= 528 then
      p2zone = true
      if not map.state.inzone then
        map.state.inzone = true
        trainer_cmd(math.floor((p.x - 528) / 16))
      end
    end
  end
  if not p2zone then map.state.inzone = nil end
  local t = map.state.targets or 0
  if t >= 1 and not map.state.door_open then
    local d = entity.find("door_a")
    if d then entity.remove(d) end
    map.state.door_open = true
  end
  if t >= 2 and not map.state.exit_opened then
    map.set_exit_locked(1, false)
    map.state.exit_opened = true
  end
  map.state.locked1 = map.exit_locked(1)
  map.state.locked2 = map.exit_locked(2)
end)

map.state.p = 2 ^ 3
