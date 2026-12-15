-- Why is player 0 not drawn in the wide test room? Try where player 1 stands and who leads.
return function(dev)
  local A, game = dev.arcade, dev.game
  dev.wait_until(function() return A.state == "play" end)
  A.debug, A.hud = false, false
  A.enter("t_run")
  dev.wait_until(function() return A.state == "play" end)
  local room = A.room
  local function cam() local c = game.native_camera() return ("native cam %.1f,%.1f %sx%s"):format(c.x, c.y, tostring(c.w), tostring(c.h)) end
  local function try(name, p1, leader)
    local s = mod.game.snapshot(0, false)
    s.room_index, s.leader_index = room.room, leader
    s.player.room_index, s.enemy.room_index = room.room, room.room
    s.player.x, s.player.prev_x, s.player.y, s.player.prev_y = 1208, 1208, 303.85, 303.85
    s.enemy.x, s.enemy.prev_x, s.enemy.y, s.enemy.prev_y = p1[1], p1[1], p1[2], p1[2]
    s.player.vx, s.player.vy, s.enemy.vx, s.enemy.vy = 0, 0, 0, 0
    dev.log(name, "apply", mod.game.apply_snapshot(s))
    dev.wait(90)
    local a, b = game.player(0), game.player(1)
    dev.log(name, ("p0 %.1f,%.1f room %s | p1 %.1f,%.1f room %s | %s"):format(a.x, a.y, tostring(a.room), b.x, b.y, tostring(b.room), cam()))
    dev.shot("k_" .. name .. "_shown")
    game.hide_body(0, true)
    dev.shot("k_" .. name .. "_hidden")
    game.hide_body(0, false)
  end
  try("closet_noleader", { 1080, 79.85 }, -1)
  try("closet_leader0", { 1080, 79.85 }, 0)
  try("near_noleader", { 1240, 303.85 }, -1)
  try("far_noleader", { 1560, 255.85 }, -1)
  try("far_leader0", { 1560, 255.85 }, 0)
end
