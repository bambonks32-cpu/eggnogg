-- Scripted test runs. Inert unless dev_script.lua sits next to main.lua (it is
-- never shipped): tools/arcade/run.sh installs one and collects what it prints
-- and the screenshots it asks for.
--
-- A script returns function(dev). It runs as a coroutine, one step per game tick
-- (or per drawn frame while it waits for something outside the game: frames also
-- pass in the pause menu and in the main menu, where there are no ticks).

local path = mod.get_path("dev_script.lua")
local probe = io and io.open(path, "r")
if not probe then return nil end
probe:close()

return function(game, arcade, parts)
  local dev = { arcade = arcade, game = game, frames = 0 }
  for name, part in pairs(parts or {}) do dev[name] = part end
  local out = assert(io.open(mod.get_path("dev_out.txt"), "w"))
  local CMD = game.CMD
  local held, co, finished, real, by_frame = 0, nil, false, false, false

  function dev.log(...)
    local parts = {}
    for i = 1, select("#", ...) do parts[i] = tostring((select(i, ...))) end
    out:write(table.concat(parts, " "), "\n")
    out:flush()
  end

  -- A short checksum of a string (Adler-32).
  function dev.sum(text)
    local a, b = 1, 0
    for i = 1, #text do
      a = (a + text:byte(i)) % 65521
      b = (b + a) % 65521
    end
    return ("%04x%04x"):format(b, a)
  end

  -- A whole-game state without the game's particles. Yule keeps those out of
  -- what two online players must agree on: they are made with random numbers
  -- of their own, at the pace of the screen, and nothing in play reads them.
  -- Two states that play the same are equal here, byte for byte. (In the blob
  -- the particles are the last 0x19900 bytes of the header; after the header
  -- come the two players and the things, 0x15C bytes each, then the tile map.
  -- Bytes 56..63 are Yule's own count of ticks since the game was started.)
  function dev.play_part(blob)
    local function int_at(at) local a, b, c, d = blob:byte(at + 1, at + 4) return a + b * 256 + c * 65536 + d * 16777216 end
    local things, tiles = int_at(8), 0
    for at = 0, 400, 4 do                        -- tilemap_w, tilemap_h ... tilemap_bytes = w * h * 4
      local w, h = int_at(at), int_at(at + 4)
      if w > 0 and h > 0 and w <= 4096 and h <= 4096 and int_at(at + 24) == w * h * 4 then tiles = w * h * 4 break end
    end
    local header = #blob - tiles - (things + 2) * 0x15C
    return blob:sub(1, 56) .. blob:sub(65, header - 0x19900) .. blob:sub(header + 1)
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

  -- From here on the real keyboard plays, not the script (see dev.keys);
  -- dev.script() hands the buttons back to the script.
  function dev.real()
    real = true
    game.script_input(false)
  end
  function dev.script()
    real, held = false, 0
    game.script_input(true)
  end

  -- Wait n drawn frames. Unlike ticks these also pass while the game is paused.
  function dev.wait_frames(n)
    by_frame = true
    for _ = 1, n or 1 do coroutine.yield() end
    by_frame = false
  end

  -- Ask tools/arcade/run.sh for something (a file it picks up and deletes). The
  -- file appears complete: written under another name, then renamed.
  local function ask(file, text)
    local request = mod.get_path(file)
    local f = assert(io.open(request .. ".part", "w"))
    f:write(text, "\n")
    f:close()
    assert(os.rename(request .. ".part", request))
    by_frame = true
    for _ = 1, 1200 do
      coroutine.yield()
      local still = io.open(request, "r")
      if not still then by_frame = false return end
      still:close()
    end
    error("nobody took " .. file)
  end

  -- Real key events, sent with xdotool: one action per line, for example
  -- dev.keys("keydown d", "keyup d", "key F5").
  function dev.keys(...) ask("key_request.txt", table.concat({ ... }, "\n")) end

  -- A screenshot of whatever is on screen, the pause menu included. The game
  -- runs on meanwhile: in play use dev.shot, which holds it still.
  function dev.snap(name) ask("shot_request.txt", name) end

  -- The key events the game window got since the last call ("down 98", "up 98").
  local events = {}
  mod.on_event(function(e)
    if e.type == "keydown" or e.type == "keyup" then events[#events + 1] = e.type:sub(4) .. " " .. tostring(e.sym) end
  end)
  function dev.events()
    local text = table.concat(events, ", ")
    events = {}
    return text
  end

  -- A screenshot of the game as it is now (tools/arcade/run.sh takes it).
  function dev.shot(name)
    local request = mod.get_path("shot_request.txt")
    local f = assert(io.open(request .. ".part", "w"))
    f:write(name, "\n")
    f:close()
    assert(os.rename(request .. ".part", request))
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

  local function resume()
    local ok, what = coroutine.resume(co)
    if not ok then finish("## ERROR " .. tostring(what) .. "\n" .. debug.traceback(co)) return end
    if coroutine.status(co) == "dead" then finish("## DONE") return end
    return what
  end

  -- Called every tick before the mod's own logic. Returns true when the script
  -- wants the game held still (a screenshot is being taken).
  function dev.tick()
    if finished then return false end
    if not co then
      local script = mod.dofile("dev_script.lua")
      co = coroutine.create(function() script(dev) end)
      game.script_input(true)
    end
    local what = not by_frame and resume()
    if not finished and not real then game.press(0, held) end
    return what == "frozen"
  end

  -- Every drawn frame. In the menus: start the Arcade once the game has settled.
  function dev.frame()
    dev.frames = dev.frames + 1
    if dev.frames == 150 then arcade.launch() end
    if co and by_frame and not finished then resume() end
  end

  return dev
end
