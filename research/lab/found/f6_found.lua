-- Foundations round 2: place fix, walking after a snapshot teleport, active room change, pose stream.
local G = mod.game
return function(lab)
  lab.section("A place fix")
  lab.reset()
  lab.place(0, { x = 600 })
  lab.run(5, nil, nil, { log = false })
  local y0, best = lab.p(0).y, 0
  lab.run(60, { {1, 1, "jump"} }, nil, { log = false, each = function() best = math.max(best, y0 - lab.p(0).y) end })
  lab.note(("placed at x=600: y=%.2f grounded=%s apex=%.1f"):format(y0, tostring(lab.p(0).grounded), best))

  lab.section("B walk after teleport: snapshot vs place, by enemy distance")
  for _, how in ipairs({ "snapshot", "place", "none" }) do
    for _, ex in ipairs({ 1000, 900, 800, 700, 650 }) do
      lab.reset()
      if how == "snapshot" then
        local s = G.snapshot(0, false)
        s.player.x, s.player.prev_x, s.player.vx = 600, 600, 0
        s.enemy.x, s.enemy.prev_x = ex, ex
        G.apply_snapshot(s)
      elseif how == "place" then
        lab.place(0, { x = 600 }); lab.place(1, { x = ex })
      else
        lab.place(1, { x = ex + 160 })   -- p0 stays at 760
      end
      local x0 = lab.p(0).x
      local trace = {}
      lab.run(60, "right", nil, { log = false, each = function(t) if t % 10 == 0 then trace[#trace + 1] = ("%d:%.1f/s%d"):format(t, lab.p(0).x - x0, lab.p(0).state) end end })
      lab.note(("%-8s enemy@%d gap=%d: %s"):format(how, ex, ex - 600, table.concat(trace, " ")))
    end
  end

  lab.section("C active room change through the snapshot")
  for _, variant in ipairs({ "top", "top+players", "top+p0", "players" }) do
    lab.reset()
    local s = G.snapshot(0, false)
    if variant:find("top") then s.room_index = 0 end
    if variant == "top+players" or variant == "players" then
      s.player.room_index, s.enemy.room_index = 0, 0
      s.player.x, s.player.prev_x = 200, 200
      s.enemy.x, s.enemy.prev_x = 300, 300
    elseif variant == "top+p0" then
      s.player.room_index = 0
      s.player.x, s.player.prev_x = 200, 200
    end
    local ok, err = G.apply_snapshot(s)
    local a = ("%-12s -> %s %s | now p0 x=%.0f room=%d, p1 x=%.0f room=%d, active=%d"):format(variant, tostring(ok), tostring(err), lab.p(0).x, lab.p(0).room, lab.p(1).x, lab.p(1).room, lab.active_room())
    lab.run(30, nil, nil, { log = false })
    lab.note(a .. (" | +30t p0 x=%.0f room=%d, p1 x=%.0f room=%d, active=%d cam=%.0f"):format(lab.p(0).x, lab.p(0).room, lab.p(1).x, lab.p(1).room, lab.active_room(), G.camera().x))
  end

  lab.section("D pose stream for ghosts")
  lab.reset()
  local last
  lab.run(150, { {1, 150, "right"}, {20, 20, "jump"}, {70, 100, "attack"}, {120, 121, "down"}, {120, 121, "jump"} }, nil, { log = false, each = function(t)
    local p = G.snapshot(0, false).player
    local key = ("%s/%s/%s/%s"):format(tostring(p.sprite_index), tostring(p.sprite_frame), tostring(p.facing), tostring(p.has_sword))
    if key ~= last then lab.note(("t=%d spr=%s x=%.1f y=%.1f st=%s anim_phase=%s"):format(t, key, p.x, p.y, tostring(p.state_id), tostring(p.anim_phase))); last = key end
  end })
end
