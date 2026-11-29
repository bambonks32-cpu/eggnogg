-- AK-47 kit for Yule maps. One contested AK-47 per match.
--
-- Rules (docs/ak47-design.md): drops into a random room at a random time after a
-- warning; pick it up empty-handed; hold attack for full auto; up/down aims
-- diagonally; 8 rounds then an automatic reload; attack during the reload throws
-- the gun; one bullet kills; the gun drops when its holder dies.
--
-- Map scripts are deterministic and rollback-safe, so the rules are strict:
-- callbacks cannot capture local variables, global tables are forbidden, and all
-- changing state lives in map.state or in per-object values. Tunables are
-- therefore plain global numbers and helpers are plain global functions.

-- Tunables (60 ticks = 1 second) ------------------------------------------
AK_MAG = 8              -- rounds per magazine
AK_FIRE_TICKS = 15      -- ticks between shots (4 per second)
AK_RELOAD_TICKS = 60    -- reload time
AK_BULLET_SPEED = 7     -- pixels per tick
AK_BULLET_LIFE = 120    -- ticks before a bullet fades
AK_DROP_MIN = 300       -- earliest drop after the match starts
AK_DROP_MAX = 900       -- latest drop
AK_WARN_TICKS = 120     -- warning time before the gun falls in
AK_ROOM_W = 528         -- pixel width of one 33-cell room
AK_GRAVITY = 0.15       -- same as the game's player gravity
AK_THROW_SPEED = 4      -- horizontal speed of a thrown gun
AK_KNOCKBACK = 4        -- horizontal shove from a thrown gun
AK_STUN_TICKS = 20      -- how long the shove keeps pushing
AK_DEBUG_DROP_X = 0     -- world x to force the drop at; 0 = random

-- Helpers -----------------------------------------------------------------

function ak_player(players, number)
  for i = 1, #players do
    if players[i].player == number then return players[i] end
  end
  return nil
end

-- Let go of the gun: it becomes a loose object with its own velocity.
function ak_release(gun, x, y, vx, vy)
  entity.set_value(gun, "mode", "loose")
  entity.set_value(gun, "holder", nil)
  entity.set(gun, { x = x, y = y, vx = vx, vy = vy, visible = true, visual_rotation = 0 })
end

function ak_schedule_drop(gun)
  entity.set_value(gun, "mode", "hidden")
  entity.set_value(gun, "timer", map.random(AK_DROP_MIN, AK_DROP_MAX))
  entity.set(gun, { visible = false, vx = 0, vy = 0 })
end

function ak_hidden(gun)
  local timer = entity.change_value(gun, "timer", -1)
  if timer > 0 then return end
  local x = AK_DEBUG_DROP_X
  if x == 0 then
    local room = map.random(0, map.room_count() - 1)
    x = room * AK_ROOM_W + map.random(48, AK_ROOM_W - 48)
  end
  entity.set_value(gun, "tx", x)
  entity.set_value(gun, "mode", "warning")
  entity.set_value(gun, "timer", AK_WARN_TICKS)
end

function ak_warning(gun)
  local timer = entity.change_value(gun, "timer", -1)
  local x = entity.value(gun, "tx")
  local warn = entity.find("warn")
  if warn then
    entity.set(warn, { x = x, y = 56, visible = timer > 0 and timer % 20 < 12 })
  end
  if timer > 0 then return end
  -- Start just under the ceiling: step down until the spot is open air.
  local y = 24
  for _ = 1, 8 do
    if not map.solid_box(x, y, 12, 8) then break end
    y = y + 16
  end
  entity.set_value(gun, "ammo", AK_MAG)
  entity.set_value(gun, "reload", 0)
  entity.set_value(gun, "cool", 0)
  ak_release(gun, x, y, 0, 0)
end

function ak_loose(gun)
  local nograb = entity.value(gun, "nograb") or 0
  if nograb > 0 then entity.set_value(gun, "nograb", nograb - 1) end
  local g = entity.get(gun)
  if g.vy >= 0 and map.solid_box(g.x, g.y + 5, 8, 2) then
    -- Resting on something solid: stop and sit on top of the tile.
    if g.vx ~= 0 or g.vy ~= 0 then
      entity.set(gun, { vx = 0, vy = 0, y = math.floor((g.y + 6) / 16) * 16 - 5 })
    end
    entity.set_value(gun, "thrower", nil)
    return
  end
  local vx = g.vx
  if vx ~= 0 and map.solid_box(g.x + (vx > 0 and 7 or -7), g.y, 2, 6) then vx = -vx * 0.3 end
  entity.set(gun, { vx = vx, vy = math.min(g.vy + AK_GRAVITY, 5) })
end

function ak_fire(gun, p, holder, face, aim)
  local dx, dy = face, 0
  if aim ~= 0 then dx, dy = face * 0.7071, aim * 0.7071 end
  local mx, my = p.x + face * 5 + dx * 9, p.y - 8 + dy * 9
  local bullet = entity.spawn("ak:bullet", {
    x = mx, y = my, vx = dx * AK_BULLET_SPEED, vy = dy * AK_BULLET_SPEED,
    values = { owner = holder, life = AK_BULLET_LIFE },
  })
  entity.set(bullet, { mirrored = face < 0, visual_rotation = aim * 45 })
  entity.spawn("ak:flash", { x = mx, y = my, values = { life = 3 } })
  entity.spawn("ak:casing", {
    x = p.x, y = p.y - 9, vx = -face * 1.2, vy = -2, values = { life = 50 },
  })
end

function ak_held(gun, players)
  local holder = entity.value(gun, "holder")
  local p = ak_player(players, holder)
  local g = entity.get(gun)
  if p == nil then                      -- the holder died: the gun falls where it was
    ak_release(gun, g.x, g.y, 0, -1)
    return
  end
  local face = p.facing
  if face == 0 then face = entity.value(gun, "face") or 1 end
  entity.set_value(gun, "face", face)
  if p.has_sword then                   -- one weapon at a time
    entity.set_value(gun, "nograb", 30)
    ak_release(gun, p.x - face * 8, p.y - 8, -face, -1.5)
    return
  end
  local aim = 0
  if p.input.up then aim = -1 elseif p.input.down then aim = 1 end
  entity.set(gun, {
    x = p.x + face * 5, y = p.y - 7, vx = 0, vy = 0,
    visible = true, mirrored = face < 0, visual_rotation = aim * 45,
  })

  local cool = entity.value(gun, "cool") or 0
  if cool > 0 then entity.set_value(gun, "cool", cool - 1) end

  local reload = entity.value(gun, "reload") or 0
  if reload > 0 then
    if p.pressed.attack then            -- attack during a reload throws the gun
      entity.set_value(gun, "reload", 0)
      entity.set_value(gun, "thrower", holder)
      entity.set_value(gun, "nograb", 20)
      ak_release(gun, p.x + face * 9, p.y - 9, face * AK_THROW_SPEED + p.vx, -2)
      return
    end
    local other = ak_player(players, 3 - holder)
    if other and math.abs(other.x - p.x) < 14 and math.abs(other.y - p.y) < 14 then
      entity.set_value(gun, "reload", 0) -- touched while reloading: fumble it
      entity.set_value(gun, "nograb", 30)
      ak_release(gun, p.x, p.y - 10, -face * 1.5, -2.5)
      return
    end
    reload = reload - 1
    entity.set_value(gun, "reload", reload)
    if reload == 0 then entity.set_value(gun, "ammo", AK_MAG) end
    return
  end

  local ammo = entity.value(gun, "ammo") or 0
  if ammo <= 0 then
    entity.set_value(gun, "reload", AK_RELOAD_TICKS)
    return
  end
  if p.input.attack and cool <= 0 then
    ak_fire(gun, p, holder, face, aim)
    entity.set_value(gun, "ammo", ammo - 1)
    entity.set_value(gun, "cool", AK_FIRE_TICKS)
  end
end

-- A loose gun touched a player: a thrown gun shoves the other player,
-- otherwise an empty-handed player picks it up.
function ak_touch(gun, number)
  local thrower = entity.value(gun, "thrower")
  local g = entity.get(gun)
  if thrower and thrower ~= number then
    local dir = g.vx >= 0 and 1 or -1
    map.set_player_velocity(number, dir * AK_KNOCKBACK, -2.5)
    map.state["stun" .. number] = AK_STUN_TICKS
    map.state["stundir" .. number] = dir
    entity.set_value(gun, "thrower", nil)
    entity.set_value(gun, "nograb", 30)
    entity.set(gun, { vx = -dir * 0.5, vy = -1.5 })
    return
  end
  if (entity.value(gun, "nograb") or 0) > 0 then return end
  local p = ak_player(map.players(), number)
  if p == nil or p.has_sword then return end
  entity.set_value(gun, "mode", "held")
  entity.set_value(gun, "holder", number)
  entity.set_value(gun, "thrower", nil)
end

-- Short-lived effects fall with gravity and vanish when their life runs out.
function ak_effect(handle, falls)
  if entity.change_value(handle, "life", -1) <= 0 then
    entity.remove(handle)
    return
  end
  if falls then
    local e = entity.get(handle)
    if e.vy >= 0 and map.solid_box(e.x, e.y + 2, 2, 2) then
      if e.vx ~= 0 or e.vy ~= 0 then entity.set(handle, { vx = 0, vy = 0 }) end
    else
      entity.set(handle, { vy = math.min(e.vy + AK_GRAVITY, 4) })
    end
  end
end

-- Callbacks ---------------------------------------------------------------

entity.on_update("ak:gun", function(gun)
  local mode = entity.value(gun, "mode")
  if mode == nil then ak_schedule_drop(gun)
  elseif mode == "hidden" then ak_hidden(gun)
  elseif mode == "warning" then ak_warning(gun)
  elseif mode == "loose" then ak_loose(gun)
  elseif mode == "held" then ak_held(gun, map.players())
  end
end)

entity.on_player_contact("ak:gun", function(gun, contact)
  if entity.value(gun, "mode") == "loose" then ak_touch(gun, contact.player) end
end)

entity.on_update("ak:bullet", function(bullet)
  if entity.change_value(bullet, "life", -1) <= 0 then
    entity.remove(bullet)
    return
  end
  local b = entity.get(bullet)
  if map.tile_at(b.x, b.y) == "m" then
    map.trigger_mine_at(b.x, b.y)
    entity.remove(bullet)
  elseif map.solid_box(b.x, b.y, 3, 2) then
    entity.remove(bullet)
  end
end)

entity.on_player_contact("ak:bullet", function(bullet, contact)
  if contact.player ~= entity.value(bullet, "owner") then
    map.defeat_player(contact.player)
    entity.remove(bullet)
  end
end)

entity.on_update("ak:flash", function(flash) ak_effect(flash, false) end)
entity.on_update("ak:casing", function(casing) ak_effect(casing, true) end)

map.on_tick(function()
  local gun = entity.find("ak")
  if not gun then return end
  local mode = entity.value(gun, "mode")
  local players = map.players()
  local g = entity.get(gun)

  for number = 1, 2 do
    local p = ak_player(players, number)

    -- A thrown gun keeps shoving its victim for a moment ("stun").
    local stun = map.state["stun" .. number] or 0
    if stun > 0 then
      map.state["stun" .. number] = stun - 1
      if p then map.set_player_velocity(number, map.state["stundir" .. number] * 2.5, p.vy) end
    end

    -- Arrow over each player pointing toward the gun while nobody holds it.
    local arrow = entity.find("arrow" .. number)
    if arrow then
      if p and (mode == "loose" or mode == "warning") then
        local target = mode == "warning" and entity.value(gun, "tx") or g.x
        entity.set(arrow, { x = p.x, y = p.y - 24, visible = true, mirrored = target < p.x })
      else
        entity.set(arrow, { visible = false })
      end
    end
  end

  -- Ammo counter over the holder.
  local hud = entity.find("hud")
  if hud then
    local p = mode == "held" and ak_player(players, entity.value(gun, "holder")) or nil
    if p then
      local clip = "a" .. (entity.value(gun, "ammo") or 0)
      if (entity.value(gun, "reload") or 0) > 0 then clip = "reload" end
      entity.set(hud, { x = p.x, y = p.y - 21, visible = true })
      entity.play_animation(hud, clip, false)
    else
      entity.set(hud, { visible = false })
    end
  end
end)
