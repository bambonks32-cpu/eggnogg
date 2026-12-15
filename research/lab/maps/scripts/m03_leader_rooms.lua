-- m03: input bits seen by map.lua, leader + room exits, vertical connection, camera.
return { settle_ticks = 30, run = function(lab)
  local C = lab.include("common")
  -- 1. which map input flag each lab button sets
  for _, b in ipairs({ "attack", "jump", "right", "left", "down", "up" }) do
    lab.reset()
    lab.run(1, b, nil, { log = false })
    local p = lab.p(0)
    lab.note(("button %s: map p1in=%s native cmd=%02x state=%d"):format(b, tostring(C.state().p1in), p.cmd, p.state))
  end
  lab.reset()
  lab.run(12, "down", nil, { log = false })
  lab.note(("held down 12 ticks: state=%d (3 = duck) map p1in=%s"):format(lab.p(0).state, tostring(C.state().p1in)))

  lab.note(("CMD_UP=%s CMD_DOWN=%s CMD_LEFT=%s CMD_RIGHT=%s CMD_JUMP=%s CMD_ATTACK=%s CMD_MENU=%s"):format(
    tostring(mod.game.CMD_UP), tostring(mod.game.CMD_DOWN), tostring(mod.game.CMD_LEFT), tostring(mod.game.CMD_RIGHT),
    tostring(mod.game.CMD_JUMP), tostring(mod.game.CMD_ATTACK), tostring(mod.game.CMD_MENU)))
  local function walk_exit(label, cmds, leader)
    lab.reset()
    for _, c in ipairs(cmds) do C.cmd(lab, c, 1) lab.place(1, { x = 700 }) lab.run(2, nil, nil, { log = false }) end
    if leader then lab.kill(1) lab.run(2, nil, nil, { log = false }) end
    local st = C.state()
    lab.place(0, { x = 1480 })
    lab.run(80, "right", nil, { log = false })
    local p = lab.p(0)
    local cx, cy = lab.camera()
    lab.note(("exit1 %s: leader=%s locked1=%s locked2=%s cmd_result=%s -> x=%.2f room=%d active=%d cam=%.1f,%.1f"):format(
      label, tostring(lab.leader()), tostring(st.locked1), tostring(st.locked2), tostring(st.cmd_result), p.x, p.room, lab.active_room(), cx, cy))
    return lab.save()
  end
  walk_exit("default lock, no leader", {}, false)
  walk_exit("unlocked, no leader", { 19 }, false)
  walk_exit("default lock, leader", {}, true)
  walk_exit("lock1+lock2, leader", { 17 }, true)
  local insmall = walk_exit("unlocked, leader", { 19 }, true)
  walk_exit("unlocked+lock2, leader", { 19, 17 }, true)
  lab.load(insmall)
  lab.show(30)
  lab.shot("m03_small_room")
  local function hole(label, blob)
    lab.load(blob)
    lab.run(200, function(t, l) local q = l.p(0) if q.x < 1680 then return "right" elseif q.x > 1700 then return "left" end return nil end, nil, { log = false, events = true })
    local p = lab.p(0)
    local cx, cy = lab.camera()
    lab.note(("hole %s: x=%.2f y=%.2f room=%d active=%d cam=%.1f,%.1f dead=%s"):format(label, p.x, p.y, p.room, lab.active_room(), cx, cy, tostring(p.dead)))
  end
  hole("unlocked", insmall)
  lab.show(30)
  lab.shot("m03_shaft")
  local s2 = walk_exit("unlocked+lock2 again", { 19, 17 }, true)
  hole("lock2", s2)
  lab.show(30)
  lab.shot("m03_hole_locked")
  -- camera in the big room: leader placed in each chamber
  lab.reset() lab.kill(1) lab.run(2, nil, nil, { log = false })
  local killed = lab.save()
  local spots = { { "A", 240, 271.85 }, { "B", 760, 271.85 }, { "C", 1200, 271.85 }, { "D", 240, 591.85 }, { "E", 760, 591.85 }, { "F", 1200, 591.85 } }
  for _, s in ipairs(spots) do
    lab.load(killed)
    lab.place(0, { x = s[2], y = s[3] - 20, vx = 0, vy = 0 })
    lab.run(5, nil, nil, { log = false })
    local cx, cy = lab.camera()
    lab.run(120, nil, nil, { log = false })
    local cx2, cy2 = lab.camera()
    local p = lab.p(0)
    lab.note(("camera chamber %s: p0 %.1f,%.1f cam after 5 ticks %.1f,%.1f after 125 %.1f,%.1f p2=%s"):format(s[1], p.x, p.y, cx, cy, cx2, cy2, lab.brief(1)))
    lab.show(20)
    lab.shot("m03_cam_" .. s[1])
  end
end }
