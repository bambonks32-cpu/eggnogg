-- The hall: the room without a clock that the Arcade starts in. Floors of
-- doors, one door for every room, in sets of three under a sign with the
-- set's name. Over each door hangs what was won behind it: the medal's sword.
-- A set that is still shut has a chain and a padlock across its doors; it
-- opens at a number of medals of any colour. A stairwell at the same place on
-- every floor leads up and down (lib/arcade.lua moves the player).
--
-- The doors, the plates over them and the signs are tiles of the hall's map
-- (tools/arcade/build_art.py): the game draws them, under the player. What
-- changes is drawn here, on top, and kept clear of where a player on the
-- floor can be: the swords, the chains, the writing.
--
-- What the player has not seen yet happens in front of them: a new medal is
-- thrown up onto its plate when they come back out of its door, and a set's
-- chains break when they first walk up to it with medals enough (until then
-- the hall says "NEW DOORS OPEN" whenever they come in). The hall remembers
-- what it has shown (lib/store.lua), so neither is ever missed.

return function(draw, art, hud, rooms, store, fx, sound)
  local H = { doors = {}, sets = {}, stairs = {}, medals = 0, near = nil, at_stairs = nil }

  local DOOR_W, DOOR_H = 32, 64           -- a door with its plate, in pixels
  local PLATE_X, PLATE_Y = 17, 9          -- where a sword's cell goes on the plate, from the door's top left corner
  local CHAIN_Y, LOCK_Y = 39, 42          -- the chain's and the padlock's cells, from the door's top
  local REACH = 13                        -- a door is yours while you are this close to its middle
  local SIGN_W = 96
  local LIGHT = { 0.93, 0.86, 0.72 }      -- the hall's own light colour (build_map.py), for what is written on its walls
  local DIM = { 0.42, 0.39, 0.34 }
  local WHITE = { 1, 1, 1 }
  local UP_ARROW, DOWN_ARROW, SPARKLE = 0x90, 0x91, 36     -- the game's font sheet; its misc sheet
  local FLOOR_MID = 64                    -- a floor is one screen high: the view's middle is this far above its floor's top
  local POP = 7                           -- ticks a door's writing takes to come up
  local RATTLE = 24                       -- ticks a tried chain shakes
  local HANG_WAIT, HANG_FLY, HANG_GLOW = 18, 22, 30   -- a new medal: a beat, its flight up to the plate, its shine there
  local BREAK_GAP, BREAK_AT, LIT = 14, 12, 40         -- a set opening: from one door to the next, a chain's last shake, the sign's flash
  local NEWS_WAIT = 20                    -- ticks of nothing happening before the hall says that doors have opened

  local by_id = {}
  local near_since = 0                    -- the tick the player came to H.near, or to H.at_stairs
  local queue, act = {}, nil              -- what is still to be shown, and what is being shown
  local told, idle = false, 0             -- the news of this visit has been told (if there was any); ticks since anything happened
  local arrived = false                   -- the player has been seen in the hall since it was entered
  local LANDS = 4                         -- ticks the game takes to stand a player on the floor they were put on
  local landing = 0                       -- the stairs have just put the player on a floor: ticks of that still to go

  -- the hall as it is built: the doors in their sets, floor by floor from the
  -- ground up and on each from left to right; a stairwell on every floor
  do
    local hub = rooms.hub
    local function in_order(a, b)
      if a[2] ~= b[2] then return a[2] > b[2] end
      return a[1] < b[1]
    end
    local marks, signs, wells = {}, {}, {}
    for i, m in ipairs(hub.marks.D or {}) do marks[i] = m end
    for i, m in ipairs(hub.marks.B or {}) do signs[i] = m end
    for i, m in ipairs(hub.marks.U or {}) do wells[i] = m end
    table.sort(marks, in_order)
    table.sort(signs, in_order)
    table.sort(wells, in_order)
    for level, m in ipairs(wells) do
      local f = hub.floors[level]
      H.stairs[level] = { level = level, x = m[1], mid = m[1] + DOOR_W / 2, floor = m[2] + 16, top = m[2] + 16 - DOOR_H,
        name = f.name, left = f.x, width = f.w }
    end
    local n = 0
    for s, from in ipairs(hub.sets or {}) do
      local sign = signs[s]
      local set = { name = from.name, needs = from.needs or 0, key = from.rooms[1], x = sign and sign[1], y = sign and sign[2], doors = {} }
      H.sets[s] = set
      for _, id in ipairs(from.rooms) do
        n = n + 1
        local m, room = marks[n], rooms[id]
        if m and room then
          local d = { id = id, room = room, set = set, place = #set.doors + 1, x = m[1], mid = m[1] + DOOR_W / 2, floor = m[2] + 16, top = m[2] + 16 - DOOR_H, tier = 0, shown = 0 }
          H.doors[#H.doors + 1], by_id[id] = d, d
          set.doors[#set.doors + 1] = d
        end
      end
    end
  end

  -- The floor a player at height `y` is on: its stairwell's entry (`floor`: the
  -- top of its floor; `left`, `width`: how far it goes, the rock at its ends
  -- included). Nil in a hall without stairs.
  function H.floor_at(y)
    for level = #H.stairs, 1, -1 do
      if H.stairs[level].floor >= y - 4 then return H.stairs[level] end
    end
    return H.stairs[1]
  end

  -- Where the view stands on that floor: its middle's height.
  function H.view_y(floor) return floor.floor - FLOOR_MID end

  -- A room's door (where a player who leaves the room comes out).
  function H.door(id) return id and by_id[id] end

  -- Read what has been won (`times`: room -> best ticks, or nil): on entering the hall.
  function H.read(times, medal_for)
    H.medals, H.near, H.at_stairs, queue, act, told, idle, arrived, landing = 0, nil, nil, {}, nil, false, 0, false, 0
    for _, d in ipairs(H.doors) do
      d.ticks = times(d.id)
      d.tier = d.ticks and medal_for(d.room, d.ticks) or 0
      d.shown = math.min(d.tier, tonumber(store.note("seen." .. d.id)) or 0)
      d.rattled, d.free = nil, false
      if d.tier > 0 then H.medals = H.medals + 1 end
      if d.tier > d.shown then queue[#queue + 1] = { kind = "medal", door = d, x = d.mid, y = d.floor, margin = 20 } end
    end
    for _, set in ipairs(H.sets) do
      local enough = H.medals >= set.needs
      set.open = enough and (set.needs == 0 or tonumber(store.note("open." .. set.key)) == 1)     -- its chains are off
      set.lit = nil
      if enough and not set.open and set.doors[1] then
        local first, last = set.doors[1], set.doors[#set.doors]
        -- (it starts as the player comes to the set's nearest door: the others are in view by then, or nearly)
        queue[#queue + 1] = { kind = "open", set = set, x = (first.mid + last.mid) / 2, y = first.floor, margin = math.max(24, (last.mid - first.mid) / 2 - 8) }
      end
    end
  end

  -- A door that is still shut was tried: its chain shakes.
  function H.refuse(door, clock)
    door.rattled = clock
    sound.locked()
  end

  local function plate(d) return d.x + PLATE_X, d.top + PLATE_Y end

  -- A new medal goes up: the sword flies from the player to its plate.
  local function hang(c, p)
    local d, t = c.door, c.t
    local px, py = plate(d)
    if t == HANG_WAIT then
      c.x0, c.y0 = p and p.x or d.mid, (p and p.y or d.floor) - 8
      sound.toss()
    elseif t == HANG_WAIT + HANG_FLY then
      if d.shown > 0 then       -- the sword that hung there falls off
        fx.chunk("arcade", hud.sword_cell(d.shown), px, py, { vx = fx.range(-0.6, 0.6), vy = -1.4, spin = fx.range(-16, 16), life = 44 })
      end
      d.shown = d.tier
      store.set_note("seen." .. d.id, d.tier)
      fx.ring(px, py, 3, 15, 14)
      fx.burst(px, py, 14, { speed_lo = 0.5, speed_hi = 1.9, up = 0.5, life_lo = 14, life_hi = 30 })
      fx.shake(2)
      sound.hung(d.tier)
    elseif t >= HANG_WAIT + HANG_FLY + HANG_GLOW then
      return true
    end
  end

  -- A set opens: its chains break, one door after the other, then its sign lights up.
  local function unchain(c, _, clock)
    local set, t = c.set, c.t
    for k, d in ipairs(set.doors) do
      local q = t - (k - 1) * BREAK_GAP
      if q == 1 then
        d.rattled = clock
        sound.rattle()
      elseif q == BREAK_AT then
        d.free, d.rattled = true, nil
        local y = d.top + LOCK_Y
        fx.chunk("arcade", art.padlock, d.x + 16, y, { vx = fx.range(-0.3, 0.3), vy = -1.7, spin = fx.range(-9, 9), life = 54 })
        fx.chunk("arcade", art.chain, d.x + 12, d.top + CHAIN_Y, { vx = -1.3, vy = -1.2, spin = -13, life = 44 })
        fx.chunk("arcade", art.chain, d.x + 20, d.top + CHAIN_Y, { vx = 1.3, vy = -1.2, spin = 13, life = 44 })
        fx.burst(d.x + 16, y + 6, 10, { speed_lo = 0.6, speed_hi = 2.0, up = 0.6, life_lo = 12, life_hi = 24 })
        fx.shake(2)
        sound.snap()
      end
    end
    if t == (#set.doors - 1) * BREAK_GAP + BREAK_AT + 8 then
      set.open, set.lit = true, clock
      store.set_note("open." .. set.key, 1)
      sound.opened()
      if set.x then
        local mx, my = set.x + SIGN_W / 2, set.y + 8
        fx.ring(mx, my, 6, 30, 16)
        fx.burst(mx, my, 16, { speed_lo = 0.8, speed_hi = 2.4, life_lo = 16, life_hi = 30 })
      end
      return true
    end
  end

  -- The player has just been put at a stairwell (lib/arcade.lua): they are at
  -- it from now on, also for the ticks the game takes to stand them on the
  -- floor once it runs again.
  function H.arrive(stairs, clock) H.near, H.at_stairs, near_since, landing = nil, stairs, clock, LANDS end

  -- Every tick in the hall: the door the player stands at, if any, or the
  -- stairwell (the second value), and what is there to be shown where the
  -- player can see it.
  function H.update(p, clock, view)
    local found, well
    if landing > 0 then
      landing, well = landing - 1, H.at_stairs
    elseif p and p.grounded then
      for _, d in ipairs(H.doors) do
        if math.abs(p.x - d.mid) <= REACH and math.abs(p.y - d.floor) < 6 then found = d break end
      end
      for _, s in ipairs(H.stairs) do
        if not found and math.abs(p.x - s.mid) <= REACH and math.abs(p.y - s.floor) < 6 then well = s break end
      end
    end
    if found ~= H.near then
      H.near, near_since = found, clock
      if found and arrived then sound.door(found.place, found.set.open) end     -- (not for the door the player has just come out of)
    end
    if well ~= H.at_stairs then
      H.at_stairs, near_since = well, clock
      if well and arrived then sound.well() end
    end
    arrived = true

    if not act and view and fx.uncovered() then
      local half, tall = view.vw / view.zoom / 2, view.vh / view.zoom / 2
      for i, c in ipairs(queue) do
        if math.abs(c.x - view.x) < half - c.margin and math.abs(c.y - 32 - view.y) < tall then
          act = table.remove(queue, i)
          act.t = 0
          break
        end
      end
    end
    if act then
      act.t, idle = act.t + 1, 0
      if (act.kind == "medal" and hang or unchain)(act, p, clock) then act = nil end
    elseif not told and p and view and fx.uncovered() then
      -- nothing more to show from here: if a set's chains wait for the player somewhere else, say so
      idle = idle + 1
      if idle >= NEWS_WAIT then
        told = true
        local here = H.floor_at(p.y)
        for _, c in ipairs(queue) do
          if c.kind == "open" then
            -- (between a door's arrow and its plate; with an arrow if it is on another floor)
            local way = here and (c.y < here.floor and " \144" or c.y > here.floor and " \145") or ""
            fx.text(math.max(p.x, view.x - view.vw / view.zoom / 2 + 68), p.y - 38, "NEW DOORS OPEN" .. way, { life = 110, rise = 0.05 })
            sound.news()
            break
          end
        end
      end
    end
    return found, well
  end

  local function wtext(text, wx, wy, c, a, outline, align)
    local gx, gy = draw.w2g(wx, wy)
    draw.gtext(text, gx, gy, 1, c[1], c[2], c[3], a or 1, align or 0.5, outline)
  end

  local function shake_of(d, clock)
    local q = d.rattled and clock - d.rattled
    if not q or q >= RATTLE then return 0 end
    return math.floor(math.sin(q * 1.9) * 2 * (1 - q / RATTLE) + 0.5)
  end

  function H.draw(A)
    local clock, v = A.clock, A.view
    -- (the hall is several screens large: only what is near the view is drawn)
    local function seen(x, y)
      return not v or (math.abs(x - v.x) < v.vw / v.zoom / 2 + 64 and math.abs(y - v.y) < v.vh / v.zoom / 2 + 64)
    end
    for _, set in ipairs(H.sets) do
      if set.x and seen(set.x + SIGN_W / 2, set.y) then
        local c = set.open and LIGHT or DIM
        if set.lit and clock - set.lit < LIT and (clock - set.lit) % 8 < 4 then c = WHITE end
        wtext(set.name, set.x + SIGN_W / 2, set.y + 4, c, 1, false)
      end
    end

    for i, d in ipairs(H.doors) do
      local px, py = plate(d)
      if not seen(d.mid, d.floor - 32) then
        -- (out of sight)
      elseif d.set.open then
        draw.sprite("arcade", hud.sword_cell(d.shown), px, py)
        if d.shown > 0 and (clock + i * 23) % 140 < 8 then draw.sprite("misc", SPARKLE, px + 4, py - 2) end
      elseif not d.free then
        local shake = shake_of(d, clock)
        draw.sprite("arcade", art.chain, d.x + 12 + shake, d.top + CHAIN_Y)
        draw.sprite("arcade", art.chain, d.x + 20 + shake, d.top + CHAIN_Y)
        draw.sprite("arcade", art.padlock, d.x + 16 + shake, d.top + LOCK_Y)
      end
    end

    -- a medal on its way up, and its shine once it hangs
    if act and act.kind == "medal" and act.x0 then
      local d, t = act.door, act.t - HANG_WAIT
      local px, py = plate(d)
      if t < HANG_FLY then
        local k = t / HANG_FLY
        local e = 1 - (1 - k) * (1 - k)
        local x, y = act.x0 + (px - act.x0) * e, act.y0 + (py - act.y0) * e - math.sin(k * math.pi) * 14
        draw.sprite("arcade", hud.sword_cell(d.tier), x, y, { angle = (1 - e) * -720 })
      elseif (t - HANG_FLY) % 10 < 6 then
        draw.sprite("misc", SPARKLE, px + ((t - HANG_FLY) % 20 < 10 and -5 or 4), py - 2)
      end
    end

    -- a stairwell's plate says where it leads
    for _, s in ipairs(H.stairs) do
      if seen(s.mid, s.floor - 32) then
        local up, down = H.stairs[s.level + 1], H.stairs[s.level - 1]
        local y = s.top + PLATE_Y
        if up then draw.sprite("glyphs", UP_ARROW, s.mid - (down and 4 or 0), y, { r = LIGHT[1], g = LIGHT[2], b = LIGHT[3] }) end
        if down then draw.sprite("glyphs", DOWN_ARROW, s.mid + (up and 4 or 0), y, { r = LIGHT[1], g = LIGHT[2], b = LIGHT[3] }) end
      end
    end

    local k = math.min(1, (clock - near_since) / POP)
    local rise = math.floor((1 - k) * (1 - k) * 4 + 0.5)

    -- at the stairwell: the floors it leads to, and the buttons that go there
    local s = H.at_stairs
    if s then
      local up, down = H.stairs[s.level + 1], H.stairs[s.level - 1]
      local left = math.max(s.mid - 28, v and v.x - v.vw / v.zoom / 2 + 4 or s.mid - 28)
      if up then wtext("\144 " .. up.name, left, s.top - (down and 21 or 16) + rise, LIGHT, k, nil, 0) end
      if down then wtext("\145 " .. down.name, left, s.top - (up and 11 or 16) + rise, LIGHT, k, nil, 0) end
      local p = A.player
      if p then
        local bob = math.floor(math.sin(clock / 9) * 1.5 + 0.5)
        if up then draw.sprite("glyphs", UP_ARROW, p.x - (down and 5 or 0), p.y - 22 + bob) end
        if down then draw.sprite("glyphs", DOWN_ARROW, p.x + (up and 5 or 0), p.y - 22 - bob) end
      end
    end

    -- at a door: what is behind it, and how to get in
    local d = H.near
    if not d then return end
    if d.set.open then
      wtext(d.room.name or d.id, d.mid, d.top - 21 + rise, LIGHT, k)
      if d.ticks then wtext(hud.time(d.ticks), d.mid, d.top - 11 + rise, LIGHT, k) end
      local p = A.player
      if p then
        local bob = math.floor(math.sin(clock / 9) * 1.5 + 0.5)
        draw.sprite("glyphs", UP_ARROW, p.x, p.y - 22 + bob)
      end
    else
      local missing = d.set.needs - H.medals
      if missing > 0 then wtext(missing == 1 and "1 MORE MEDAL" or (missing .. " MORE MEDALS"), d.mid, d.top - 16 + rise, DIM, k) end
    end
  end

  return H
end
