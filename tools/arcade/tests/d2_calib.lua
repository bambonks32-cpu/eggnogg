-- Calibration: where the game draws a tile and a player's body under the mod's camera.
-- Screenshots with the body shown and hidden; tools compare them (see docs/arcade-status.md).
return function(dev)
  local A, game = dev.arcade, dev.game
  dev.wait_until(function() return A.state == "play" end)
  A.debug = false
  for _, id in ipairs({ "t_eggs", "t_run" }) do
    A.enter(id)
    dev.wait_until(function() return A.state == "play" end)
    dev.wait(30)
    local p = game.player(0)
    dev.log(id, "p0", p.x, p.y, "sprite", p.sprite, "facing", p.facing, "cam", A.cam.x, A.cam.y, A.cam.zoom, "room", A.room.x, A.room.y)
    A.hud = false
    dev.shot("c_" .. id .. "_shown")
    game.hide_body(0, true)
    dev.shot("c_" .. id .. "_hidden")
    game.hide_body(0, false)
    A.hud = nil
  end
end
