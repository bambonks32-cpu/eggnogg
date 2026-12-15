-- m04: camera and view: vertical follow in a tall room, small rooms, render camera, map camera.
return { settle_ticks = 30, run = function(lab)
  local C = lab.include("common")
  local function cam() local x, y = lab.camera() return x, y end
  local snapc = function() local s = mod.game.camera() local l = {} for k, v in pairs(s or {}) do l[#l+1] = k .. "=" .. tostring(v) end table.sort(l) return table.concat(l, " ") end
  lab.note("mod.game.camera(): " .. snapc())
  lab.reset() lab.kill(1) lab.run(2, nil, nil, { log = false })
  local killed = lab.save()
  -- 1. leader dropped into chamber D, camera per tick
  lab.load(killed)
  lab.place(0, { x = 240, y = 571, vx = 0, vy = 0 })
  local rows = {}
  lab.run(400, nil, nil, { log = false, each = function(t)
    if t <= 10 or t % 20 == 0 then local x, y = cam() local p = lab.p(0) rows[#rows+1] = ("%d:%.1f/%.1f(p%.1f,%.1f)"):format(t, x, y, p.x, p.y) end end })
  lab.note("D drop: " .. table.concat(rows, " "))
  lab.note("mod.game.camera() in D: " .. snapc())
  lab.show(3) lab.shot("m04_D_settled")
  -- render camera on the same spot (whole room height at zoom .25)
  for _, z in ipairs({ { 768, 320, 0.25 }, { 768, 320, 0.5 }, { 240, 560, 1 }, { 900, 320, 0.25 } }) do
    local ok, err = mod.game.set_render_camera(z[1], z[2], z[3], { hide_pause_button = true })
    lab.show(2)
    lab.note(("set_render_camera(%s,%s,%s) -> %s %s ; native cam %.1f"):format(z[1], z[2], z[3], tostring(ok), tostring(err), (cam())))
    lab.shot(("m04_render_%d_%d_z%s"):format(z[1], z[2], tostring(z[3]):gsub("%.", "")))
  end
  local ok, err = mod.game.set_render_camera(0, 0, 0.1)
  lab.note("render zoom 0.1 -> " .. tostring(ok) .. " " .. tostring(err))
  mod.game.clear_render_camera()
  -- 2. leader in chamber A jumping: camera y
  lab.load(killed)
  lab.place(0, { x = 200 })
  rows = {}
  lab.run(60, { { 1, 1, "jump" } }, nil, { log = false, each = function(t)
    if t % 4 == 0 then local x, y = cam() rows[#rows+1] = ("%d:%.1f(p%.1f)"):format(t, y, lab.p(0).y) end end })
  lab.note("A jump cam y: " .. table.concat(rows, " "))
  -- 3. leader along chamber A floor: camera x vs player x (clamp at room edges)
  rows = {}
  for _, x in ipairs({ 30, 60, 120, 200, 300, 400, 480 }) do
    lab.load(killed) lab.place(0, { x = x }) lab.run(300, nil, nil, { log = false })
    local cx, cy = cam() rows[#rows+1] = ("x%d->%.1f,%.1f"):format(x, cx, cy)
  end
  lab.note("A floor cam: " .. table.concat(rows, " "))
  -- 4. map camera (cmd 8: set_camera_point(240,160,2)) and clear (cmd 9)
  lab.reset()
  C.cmd(lab, 8, 1) lab.place(1, { x = 700 })
  lab.show(10)
  lab.note("after cmd 8: " .. C.fmt_state(C.state(), { "cmd", "cmd_result" }) .. (" native cam %.1f"):format((cam())))
  lab.shot("m04_mapcam_240_160_z2")
  C.cmd(lab, 9, 1) lab.place(1, { x = 700 })
  lab.show(10)
  lab.note("after cmd 9: " .. C.fmt_state(C.state(), { "cmd", "cmd_result" }))
  lab.shot("m04_mapcam_cleared")
  -- 5. small room (20x10) and tiny room (10x8): leader at several x
  lab.reset()
  C.cmd(lab, 19, 1) lab.place(1, { x = 700 }) lab.run(2, nil, nil, { log = false })
  lab.kill(1) lab.run(2, nil, nil, { log = false })
  lab.place(0, { x = 1480 })
  lab.run(80, "right", nil, { log = false })
  local insmall = lab.save()
  rows = {}
  for _, x in ipairs({ 1560, 1600, 1650, 1700, 1750, 1800, 1840 }) do
    lab.load(insmall) lab.place(0, { x = x, y = 200 }) lab.run(300, nil, nil, { log = false })
    local cx, cy = cam() local p = lab.p(0) rows[#rows+1] = ("x%d->%.1f,%.1f(p%.1f,%.1f r%d)"):format(x, cx, cy, p.x, p.y, p.room)
  end
  lab.note("small cam: " .. table.concat(rows, " "))
  -- fall to shaft, walk to tiny
  lab.load(insmall)
  lab.run(200, function(t, l) local q = l.p(0) if q.x < 1680 then return "right" elseif q.x > 1700 then return "left" end return nil end, nil, { log = false })
  lab.note(("in shaft: room=%d active=%d p2=%s"):format(lab.p(0).room, lab.active_room(), lab.brief(1)))
  lab.run(150, "right", nil, { log = false, events = true })
  local p = lab.p(0)
  local wx, wy = lab.camera()
  lab.note(("walk right in shaft: x=%.1f y=%.1f room=%d active=%d cam=%.1f,%.1f leader=%s"):format(p.x, p.y, p.room, lab.active_room(), wx, wy, tostring(lab.leader())))
  lab.show(30) lab.shot("m04_tiny")
  local intiny = lab.save()
  rows = {}
  for _, x in ipairs({ 1860, 1900, 1990 }) do
    lab.load(intiny) lab.place(0, { x = x, y = 420 }) lab.run(300, nil, nil, { log = false })
    local cx, cy = cam() local q = lab.p(0) rows[#rows+1] = ("x%d->%.1f,%.1f(p%.1f,%.1f r%d)"):format(x, cx, cy, q.x, q.y, q.room)
  end
  lab.note("tiny cam: " .. table.concat(rows, " "))
end }
