-- Scripted test runs. Inert unless dev_script.lua sits next to main.lua (it is
-- never shipped): tools/arcade/run.sh installs one and collects what it prints
-- and the screenshots it asks for.
--
-- A script returns function(dev). It runs as a coroutine, one step per game tick.

local path = mod.get_path("dev_script.lua")
local probe = io and io.open(path, "r")
if not probe then return nil end
probe:close()

return function(game, arcade, parts)
  local dev = { arcade = arcade, game = game, frames = 0 }
  for name, part in pairs(parts or {}) do dev[name] = part end
  local out = assert(io.open(mod.get_path("dev_out.txt"), "w"))
  local CMD = game.CMD
  local held, co, finished = 0, nil, false

  function dev.log(...)
    local parts = {}
    for i = 1, select("#", ...) do parts[i] = tostring((select(i, ...))) end
    out:write(table.concat(parts, " "), "\n")
    out:flush()
  end

  local function mask_of(buttons)
    if type(buttons) == "number" then return buttons end
    local m = 0
    for name in tostring(buttons or ""):gmatch("%a+") do m = m + (CMD[name] or error("no button " .. name)) end
    return m
  end

  -- Hold these buttons ("right jump", a mask, or nil for none) for n ticks.
  function dev.hold(buttons, n)
    held = mask_of(buttons)
    for _ = 1, n or 1 do coroutine.yield() end
    held = 0
  end
  -- Hold these buttons from now on (until the next set or hold).
  function dev.set(buttons) held = mask_of(buttons) end
  function dev.step() coroutine.yield() end
  function dev.wait(n) dev.hold(nil, n) end
  function dev.wait_until(fn, limit)
    for i = 1, limit or 3000 do
      if fn() then return i end
      coroutine.yield()
    end
    error("wait_until: gave up")
  end

  -- A screenshot of the game as it is now (tools/arcade/run.sh takes it).
  function dev.shot(name)
    local request = mod.get_path("shot_request.txt")
    local f = assert(io.open(request, "w"))
    f:write(name, "\n")
    f:close()
    for _ = 1, 600 do
      coroutine.yield("frozen")
      local still = io.open(request, "r")
      if not still then return end
      still:close()
    end
  end

  local function finish(message)
    finished = true
    dev.log(message)
    out:close()
    local f = io.open(mod.get_path("dev_done.txt"), "w")
    if f then f:write(message, "\n") f:close() end
  end

  -- Called every tick before the mod's own logic. Returns true when the script
  -- wants the game held still (a screenshot is being taken).
  function dev.tick()
    if finished then return false end
    if not co then
      local script = mod.dofile("dev_script.lua")
      co = coroutine.create(function() script(dev) end)
      game.block_controls(0, true)
      game.block_controls(1, true)
    end
    local ok, what = coroutine.resume(co)
    if not ok then finish("## ERROR " .. tostring(what) .. "\n" .. debug.traceback(co)) return false end
    if coroutine.status(co) == "dead" then finish("## DONE") return false end
    game.press(0, held)
    return what == "frozen"
  end

  -- In the menus: start the Arcade once the game has settled.
  function dev.frame()
    dev.frames = dev.frames + 1
    if dev.frames == 150 then arcade.launch() end
  end

  return dev
end
