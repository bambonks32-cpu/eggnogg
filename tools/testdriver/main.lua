-- Development-only test driver. Not part of any release.
--
-- Copy this folder to <game>/mods/ak_testdriver. After the menu has settled it
-- starts a local match on the last map selector (the newest custom map) and then
-- plays the inputs in scenario.lua, one row per span of gameplay ticks:
--   { from_tick, to_tick, player (0 or 1), {"left","attack",...} }
-- Positions of both players are logged every 30 ticks so a run can be checked
-- from mods/modframework.log without watching the screen.

local bit = require("bit")
local CMD = {
  attack = mod.game.CMD_ATTACK, jump = mod.game.CMD_JUMP, right = mod.game.CMD_RIGHT,
  left = mod.game.CMD_LEFT, up = mod.game.CMD_UP, down = mod.game.CMD_DOWN,
}

local ok, scenario = pcall(mod.dofile, "scenario.lua")
if not ok or type(scenario) ~= "table" then
  mod.warn("no usable scenario.lua: " .. tostring(scenario))
  scenario = {}
end

local frames, started, tick0 = 0, false, nil

mod.on_frame(function()
  frames = frames + 1
  if started or frames < 150 then return end
  started = true
  local count = mod.game.map_count()
  local selector = count - 1
  mod.log(("map_count=%s, starting match on selector %s"):format(tostring(count), tostring(selector)))
  mod.game.set_map_selector(selector)
  local started_ok, err = mod.game.start_match(selector)
  mod.log(("start_match -> %s %s"):format(tostring(started_ok), tostring(err)))
end)

mod.on_tick(function()
  if not started or mod.ui.state_name() ~= "game" then return end
  local now = mod.game.tick_count()
  tick0 = tick0 or now
  local t = now - tick0
  local masks = { [0] = 0, [1] = 0 }
  for _, row in ipairs(scenario) do
    if t >= row[1] and t <= row[2] then
      for _, name in ipairs(row[4]) do masks[row[3]] = bit.bor(masks[row[3]], CMD[name] or 0) end
    end
  end
  for player = 0, 1 do
    mod.game.block_raw_input(player, true)
    mod.game.set_input(player, masks[player], 1, true)
  end
  if t % 30 == 0 then
    local a, b = mod.game.snapshot(0, false), mod.game.snapshot(1, false)
    mod.log(("t=%d p0=(%.0f,%.0f) p1=(%.0f,%.0f)"):format(t,
      a.player_x or -1, a.player_y or -1, b.player_x or -1, b.player_y or -1))
  end
end)
