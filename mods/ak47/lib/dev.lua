-- Development harness: scripted test matches. Inert unless the mod folder has a
-- dev_scenario.lua (never shipped; tools/cloud/test_mod.sh installs one).
--
-- A scenario is a table. Every field is optional:
--   map, start_frame        start a match on this selector after this many frames
--   inputs = {{from, to, player, {"left", "attack", ...}}}   scripted buttons
--   real_input = true       use the keyboard instead of `inputs`
--   drop = {tick, kind, offset, spacing}   drop weapons next to player 0
--   sword = {tick, offset}  a rapier on the floor
--   teleport = {{tick, player, seat = bool, deck = bool, dx}}   onto the bike / tank
--   portals = {{tick, colour, hit_x, hit_y, from_x, from_y}}
--   craters = {{tick, offset, y, radius}}
--   court = {{tick, place = {p0_dx, p1_dx}, give = player}}   basketball scenes
--   log_every, log_frames, sound_trace, mute_mod, probe = {{tick, name, volume, step, master}}

return function(env)       -- env: native, sound, portals, basketball, world
  local file = io.open(mod.get_path("dev_scenario.lua"), "r")
  if not file then return nil end
  file:close()
  local ok, scenario = pcall(mod.dofile, "dev_scenario.lua")
  if not ok or type(scenario) ~= "table" then
    mod.warn("dev_scenario.lua ignored: " .. tostring(scenario))
    return nil
  end
  mod.log("development scenario loaded")

  local bit = require("bit")
  local native, sound, portals, basketball, world =
    env.native, env.sound, env.portals, env.basketball, env.world
  local CMD = env.CMD
  local D = { scenario = scenario, scripted = not scenario.real_input, places_drops = scenario.drop ~= nil }
  local tick = 0

  local function at(list, fn)                -- run fn(row) for rows due this tick
    for _, row in ipairs(list or {}) do
      if (row.tick or row[1]) == tick then fn(row) end
    end
  end

  -- The scripted buttons for a player this tick.
  function D.input(index, t)
    local mask = 0
    for _, row in ipairs(scenario.inputs or {}) do
      if row[3] == index and t >= row[1] and t <= row[2] then
        for _, name in ipairs(row[4]) do mask = bit.bor(mask, CMD[name] or 0) end
      end
    end
    return mask
  end

  -- Before the weapons tick: place things.
  function D.before(t, players, weapons)
    tick = t
    if scenario.mute_mod then sound.volume = 0 end
    if t == 1 then
      portals.log = function(text) mod.log(("t=%d %s"):format(tick, text)) end
      if scenario.sound_trace then
        sound.trace = function(name, played, err)
          mod.log(("sfx t=%d %s %s %s"):format(tick, name, tostring(played), tostring(err)))
        end
      end
    end
    local p0 = players[0]
    if scenario.drop and t == scenario.drop.tick then
      local wanted, n = scenario.drop.kind, 0
      for i = 1, #weapons do
        local match = not wanted or wanted == "all" or wanted == weapons[i].kind
        if type(wanted) == "table" then
          for _, k in ipairs(wanted) do if k == weapons[i].kind then match = true end end
        end
        if match then
          weapons[i].force_drop(p0.x + (scenario.drop.offset or 0) + n * (scenario.drop.spacing or 0))
          n = n + 1
        end
      end
    end
    if scenario.sword and scenario.sword.tick == t then
      native.spawn_sword(p0, p0.x + (scenario.sword.offset or 0), p0.y - 1, 0, 0)
    end
    at(scenario.teleport, function(tp)
      local p = players[tp.player]
      for i = 1, #weapons do
        local w, s = weapons[i], weapons[i].state
        if p and s.mode == "active" and w.kind == "bike" and tp.seat then
          local x, y = w.to_world(-3, -10)                       -- just above the seat
          native.set_position(p.ptr, x, y)
          native.set_velocity(p.ptr, 0, 0.5)
        elseif p and s.mode == "active" and w.kind == "tank" and not tp.seat then
          local x, y = w.to_world(tp.deck and (tp.dx or 0) * s.face or -4, tp.deck and -28 or -42)
          native.set_position(p.ptr, x, y)
          native.set_velocity(p.ptr, 0, 0.5)
        end
      end
    end)
    at(scenario.portals, function(pp)
      mod.log(("dev: portal %d at (%d,%d) -> %s"):format(pp[2], pp[3], pp[4],
        tostring(portals.place(pp[2], pp[3], pp[4], pp[5], pp[6]))))
    end)
    at(scenario.craters, function(c)
      world.crater(p0.x + (c.offset or 0), c.y or p0.y, c.radius or 36)
    end)
    local court = basketball.court()
    if court then
      at(scenario.court, function(scene)
        for i = 0, 1 do
          local dx = scene.place and scene.place[i + 1]
          if dx and players[i] then
            native.teleport(players[i].ptr, court.mid + dx, court.floor)
            native.set_velocity(players[i].ptr, 0, 0)
            players[i].x, players[i].y = court.mid + dx, court.floor
          end
        end
        if scene.give then basketball.dev_give(scene.give) end
      end)
    end
    at(scenario.probe, function(pr)                          -- known sounds at known times
      if pr.master then mod.log("set_sfx_volume -> " .. tostring(mod.audio.set_sfx_volume(pr.master))) end
      local played, err = mod.audio.play_sfx(("assets/sfx/%s_%d.wav"):format(pr[2], pr.step or 1), { volume = pr[3] })
      mod.log(("probe t=%d %s vol=%.2f -> %s %s"):format(t, pr[2], pr[3], tostring(played), tostring(err)))
    end)
  end

  -- After everything ticked: the log line.
  function D.after(t, players, weapons, cmds, view, frames)
    if scenario.log_frames and t % 120 == 0 then mod.log(("dev: frames %d at tick %d"):format(frames, t)) end
    if t == 1 then
      mod.log(("dev: camera (%.0f,%.0f %dx%d) map %dx%d"):format(view.cam_x, view.cam_y, view.cam_w, view.cam_h, view.map_w, view.map_h))
    end
    if t % (scenario.log_every or 30) ~= 0 then return end
    local parts = {}
    for i = 1, #weapons do
      local s = weapons[i].state
      if s.mode ~= "hidden" then
        local extra = ""
        if s.tilt then
          extra = (" tilt=%.1f hp=%d top=%d%d"):format(s.tilt, s.hp, s.standing[0] and 1 or 0, s.standing[1] and 1 or 0)
        elseif s.sf then
          extra = (" ang=%.0f vx=%.1f gr=%s j=%d sf=%.1f sr=%.1f"):format(s.angle, s.vx, tostring(s.grounded), s.jumps, s.sf, s.sr)
        end
        parts[#parts + 1] = ("%s:%s h=%s ammo=%d rl=%d shots=%d aim=%.0f at(%.0f,%.0f)%s"):format(
          weapons[i].kind, s.mode, tostring(s.holder), s.ammo, s.reload, #s.bullets, s.aim, s.x, s.y, extra)
        local b = s.bullets[1]
        if b then parts[#parts + 1] = ("bullet(%.0f,%.0f v%.1f,%.1f)"):format(b.x, b.y, b.vx, b.vy) end
      end
    end
    local bs = basketball.state
    if bs.active and bs.ball then
      local s0, s1 = native.scores()
      parts[#parts + 1] = ("court holder=%s ball(%.0f,%.0f v%.1f,%.1f) mode=%s meter=%.2f dist=%.0f ft=%s score=%d-%d"):format(
        tostring(bs.holder), bs.ball.x, bs.ball.y, bs.ball.vx, bs.ball.vy, bs.hs and bs.hs.mode or "-",
        bs.hs and bs.hs.meter or 0, bs.hs and bs.hs.dist or 0, bs.ft and (bs.ft.phase .. bs.ft.left) or "-", s0, s1)
    end
    for k = 1, 2 do
      local pp = portals.portals[k]
      if pp then parts[#parts + 1] = ("portal%d(%.0f,%.0f n%d,%d)"):format(k, pp.x, pp.y, pp.nx, pp.ny) end
    end
    local a, b = players[0], players[1]
    mod.log(("t=%d %s | p0=(%.0f,%.0f v%.1f,%.1f s%d f%d c%x) p1=(%.0f,%.0f v%.1f,%.1f s%d f%d)"):format(
      t, table.concat(parts, " ; "), a.x, a.y, a.vx, a.vy, a.state, a.sprite, cmds[0], b.x, b.y, b.vx, b.vy, b.state, b.sprite))
  end

  -- Start the scenario's match once the game has had time to boot.
  function D.frame(frames)
    if frames == (scenario.start_frame or 150) then
      local selector = scenario.map or 0
      mod.game.set_map_selector(selector)
      mod.log(("dev: start_match(%d) -> %s"):format(selector, tostring(mod.game.start_match(selector))))
    end
  end

  return D
end
