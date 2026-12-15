-- m08: appearance colours, custom tile looks, room_tiles per room, cost of map.lua, goal tiles.
return { settle_ticks = 30, run = function(lab)
  local env = lab.env.name
  -- cost of simulate_ticks on this package
  lab.reset()
  local c0 = os.clock()
  lab.run(3000, nil, nil, { log = false })
  lab.note(("[%s] 3000 simulated ticks idle: %.3f s"):format(env, os.clock() - c0))
  lab.reset()
  c0 = os.clock()
  lab.run(3000, function(t) return (t % 40 < 20) and "right+jump" or "left+attack" end, "attack", { log = false })
  lab.note(("[%s] 3000 simulated ticks busy: %.3f s"):format(env, os.clock() - c0))
  -- room_tiles per room
  for r = 0, 4 do
    local ok, rt = pcall(mod.game.room_tiles, r)
    if ok and type(rt) == "table" then
      lab.note(("room_tiles(%d): room=%s w=%s h=%s origin=%s,%s n=%d"):format(r, tostring(rt.room), tostring(rt.w), tostring(rt.h), tostring(rt.origin_x), tostring(rt.origin_y), rt.ids and #rt.ids or -1))
    else lab.note(("room_tiles(%d): %s"):format(r, tostring(rt))) end
  end
  local rt = mod.game.room_tiles(0)
  -- column 40+ exists? sample id at (row 17, col 40) and (row 11, col 50 = target)
  local function at(c, r) return rt.ids[r * (rt.w or 33) + c + 1] end
  lab.note(("room_tiles(0) id row17 col5=%s col40=%s; room_tile(51,12)=%s"):format(tostring(at(5, 17)), tostring(at(40, 17)), tostring((mod.game.room_tile(51, 12) or {}).id)))
  -- screenshots of each chamber through the render camera
  if env ~= "trainer_test_nolua" then
    for _, c in ipairs({ { "A", 256, 168 }, { "B", 768, 168 }, { "C", 1264, 168 }, { "D", 256, 512 }, { "E", 768, 512 }, { "F", 1264, 512 }, { "all", 768, 320, 0.25 } }) do
      mod.game.set_render_camera(c[2], c[3], c[4] or 1, { hide_pause_button = true })
      lab.show(25)
      lab.shot(("m08_%s_%s"):format(env, c[1]))
    end
    mod.game.clear_render_camera()
  end
  -- goal: put p1 on the waving eggnogg '^' (80,36) and on '1' (86,36)
  for _, g in ipairs({ { "^", 1288 }, { "1", 1384 } }) do
    lab.reset()
    lab.kill(1) lab.run(2, nil, nil, { log = false })
    lab.place(0, { x = g[2], y = 560, vx = 0, vy = 0 })
    lab.run(240, nil, nil, { log = false, events = true })
    local s0, s1 = lab.scores()
    local sc, ec = lab.countdown()
    lab.note(("goal %s: p0 %.1f,%.1f st%d scores %d-%d end_countdown=%d state=%s"):format(g[1], lab.p(0).x, lab.p(0).y, lab.p(0).state, s0, s1, ec, tostring(mod.ui.state_name())))
  end
end }
