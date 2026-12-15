-- Lab: scripted experiments on the real game rules, many per launch.
--
-- tools/lab/run.sh installs this mod together with a script (lab_script.lua)
-- that returns function(lab). The script runs in a coroutine once a match has
-- started; lab.run() advances the game with Yule's simulate_ticks (no waiting
-- for real time) and logs both players every tick to lab_out.txt.
--
-- A research tool: it reads and writes game memory through LuaJIT's FFI with
-- the addresses Yule's own source uses. Nothing here ships in a mod.

local ffi = require("ffi")
local bit = require("bit")

local U8, I8, U32, I32, F32 = ffi.typeof("uint8_t*"), ffi.typeof("int8_t*"),
  ffi.typeof("uint32_t*"), ffi.typeof("int32_t*"), ffi.typeof("float*")
local ADDR_PLAYERS, ADDR_THINGS, THING_SIZE, THING_SLOTS = 0x542058, 0x542080, 0x15C, 16
local CMD = { attack = 0x01, jump = 0x02, right = 0x04, left = 0x08, down = 0x10, up = 0x20 }

local function u8(a) return ffi.cast(U8, a) end
local function f32(a) return ffi.cast(F32, a) end
local function i32(a) return ffi.cast(I32, a) end

-- lab_script.lua returns function(lab), or {run = function(lab), map = selector,
-- settle_ticks = ticks to simulate after the countdown before the base state is
-- saved, seed = RNG seed set at that moment (false keeps the game's own),
-- mute = false to leave the game's sounds on}.
local script_ok, script = pcall(mod.dofile, "lab_script.lua")
local settings = { map = 5, start_frame = 150, wait_ticks = 1, settle_ticks = 30, seed = 12345, mute = true }
if script_ok and type(script) == "table" then
  for k, v in pairs(script) do settings[k] = v end
  script = script.run
end
if not script_ok or type(script) ~= "function" then
  mod.warn("lab: no usable lab_script.lua (" .. tostring(script) .. ")")
  return
end

local out = assert(io.open(mod.get_path("lab_out.txt"), "w"))
local function emit(line) out:write(line, "\n") end

local lab = { tick = 0, cmd = CMD, logging = true, bit = bit, ffi = ffi }
local game = mod.game

-- The environment the runner installed: lab.env.name, and lab.spots when the map
-- package has a spots.lua (named places in world pixels).
do
  local ok, env = pcall(mod.dofile, "lab_env.lua")
  lab.env = ok and type(env) == "table" and env or { name = "?" }
  local ok2, spots = pcall(mod.dofile, "lab_spots.lua")
  lab.spots = ok2 and type(spots) == "table" and spots or {}
end

-- Load a helper file that sits next to the script (run.sh copies the script's
-- sibling *.lua files): lab.include("common") runs common.lua once and returns
-- what it returns.
local included = {}
function lab.include(name)
  if included[name] == nil then
    local value = mod.dofile("inc/" .. name .. ".lua")
    included[name] = value == nil and true or value
  end
  return included[name]
end

local budget_until = 0                   -- os.clock() at which a fast run yields to let a frame draw

------------------------------------------------------------------ reading

function lab.ptr(i) return tonumber(ffi.cast(U32, ADDR_PLAYERS)[i]) end

-- Typed raw access to a player's struct (or any address when `i` is a pointer > 1).
local CASTS = { u8 = U8, i8 = I8, u32 = U32, i32 = I32, f32 = F32 }
function lab.peek(i, offset, kind)
  local base = i > 1 and i or lab.ptr(i)
  return tonumber(ffi.cast(CASTS[kind or "u8"], base + offset)[0])
end
function lab.poke(i, offset, kind, value)
  local base = i > 1 and i or lab.ptr(i)
  ffi.cast(CASTS[kind or "u8"], base + offset)[0] = value
end

local function read_thing(ptr, t)
  local b = u8(ptr)
  t.ptr, t.active, t.type = ptr, b[0], b[1]
  t.x, t.y, t.px, t.py = f32(ptr + 0x24)[0], f32(ptr + 0x28)[0], f32(ptr + 0x2C)[0], f32(ptr + 0x30)[0]
  t.vx, t.vy = f32(ptr + 0x34)[0], f32(ptr + 0x38)[0]
  t.sprite = i32(ptr + 0x04)[0]
  t.state, t.timer, t.anim = b[0x78], tonumber(ffi.cast(U32, ptr + 0x8C)[0]), f32(ptr + 0x94)[0]
  t.facing, t.room = ffi.cast(I8, ptr)[0x98], ffi.cast(I8, ptr)[0x9B]
  t.unarmed, t.sword = b[0x11], b[0x11] == 0
  t.cmd, t.prev_cmd, t.jump_buf, t.attack_buf = b[0x9F], b[0x9E], b[0xA0], b[0xA1]
  t.col, t.prev_col = b[0xAD], b[0xAC]
  t.grounded = bit.band(b[0xAD], 1) ~= 0
  t.respawn = i32(ptr + 0x18)[0]
  t.dead = b[0x78] == 8 or b[0x78] == 9
  return t
end

-- Player i (0 or 1) as a fresh table, or nil when it does not exist.
function lab.p(i)
  local ptr = lab.ptr(i)
  if ptr == 0 then return nil end
  return read_thing(ptr, { index = i })
end

-- Every active thing that is not one of the two live player objects.
function lab.things()
  local list, p0, p1 = {}, lab.ptr(0), lab.ptr(1)
  for slot = 0, THING_SLOTS - 1 do
    local ptr = ADDR_THINGS + slot * THING_SIZE
    if u8(ptr)[0] ~= 0 and ptr ~= p0 and ptr ~= p1 then
      list[#list + 1] = read_thing(ptr, { slot = slot })
    end
  end
  return list
end

function lab.solid(x, y) return game.is_solid(x, y) end

-- The y of the first solid pixel row at or below (x, y): the top of the floor
-- there. When (x, y) is itself inside something solid (the ceiling at the top of
-- a room, when y is left out), that block is skipped first.
function lab.floor_y(x, y)
  y = math.floor(y or 0)
  local yy, limit = y, y + 600
  while yy < limit and game.is_solid(x, yy) do yy = yy + 1 end
  while yy < limit do
    if game.is_solid(x, yy) then return yy end
    yy = yy + 1
  end
  return nil
end

function lab.scores() return i32(0x55A314)[0], i32(0x55A318)[0] end
function lab.camera() return f32(0x55A360)[0], f32(0x55A364)[0] end
function lab.active_room() return i32(0x541E08)[0] end
function lab.countdown() return i32(0x542048)[0], i32(0x542044)[0] end   -- start, end

-- The player with the right of way (the one the GO arrow is for): 0, 1 or nil.
function lab.leader()
  local ptr = tonumber(ffi.cast(U32, 0x541E0C)[0])
  if ptr == 0 then return nil end
  return ptr == lab.ptr(0) and 0 or (ptr == lab.ptr(1) and 1 or nil)
end

------------------------------------------------------------------ writing

local sword_new = ffi.cast("uint8_t* (__cdecl *)(void)", 0x421C30)
local player_die = ffi.cast("void (__cdecl *)(int)", 0x422830)

-- Put player i somewhere. Fields: x, y, vx, vy, facing (1/-1), sword (bool).
-- y = "floor" (default when x is given without y) drops them onto the floor under x.
function lab.place(i, f)
  local ptr = lab.ptr(i)
  local x = f.x or f32(ptr + 0x24)[0]
  local y = f.y
  if f.x and (y == nil or y == "floor") then
    local top = lab.floor_y(x, f.from_y or 0)
    y = top and top - 0.15 or nil                    -- where the game rests the feet
  end
  y = y or f32(ptr + 0x28)[0]
  f32(ptr + 0x24)[0], f32(ptr + 0x28)[0] = x, y
  f32(ptr + 0x2C)[0], f32(ptr + 0x30)[0] = x, y
  if f.vx or f.x then f32(ptr + 0x34)[0] = f.vx or 0 end
  if f.vy or f.x then f32(ptr + 0x38)[0] = f.vy or 0 end
  if f.facing then ffi.cast(I8, ptr)[0x98] = f.facing end
  if f.sword ~= nil then u8(ptr)[0x11] = f.sword and 0 or 1 end
end

-- A loose rapier at (x, y) moving at (vx, vy). `owner` (0/1, default 0) is the
-- player it will not hurt, the way the game marks a dropped sword.
function lab.spawn_sword(x, y, vx, vy, owner)
  local sword = sword_new()
  if sword == nil then return nil end
  local addr = tonumber(ffi.cast("uintptr_t", sword))
  f32(addr + 0x24)[0], f32(addr + 0x28)[0] = x, y
  f32(addr + 0x34)[0], f32(addr + 0x38)[0] = vx or 0, vy or 0
  u8(addr)[0x89] = 0x0F
  local ob = u8(lab.ptr(owner or 0))
  u8(addr)[0x0C], u8(addr)[0x0B] = ob[0x0C], ob[0x0B]
  return addr
end

function lab.kill(i) player_die(lab.ptr(i)) end

function lab.save() return assert(game.full_state_blob()) end
function lab.load(blob) assert(game.apply_full_state_blob(blob)) end
function lab.reset() lab.load(lab.base) end

------------------------------------------------------------------ inputs

local masks = {}
local function mask_of(spec)
  if type(spec) == "number" then return spec end
  if spec == nil or spec == "" then return 0 end
  local m = masks[spec]
  if m then return m end
  m = 0
  for name in spec:gmatch("%a+") do
    m = bit.bor(m, CMD[name] or error("unknown button '" .. name .. "'", 3))
  end
  masks[spec] = m
  return m
end
lab.mask = mask_of

-- An input source is: nil (nothing), "right+attack" (held), a number (mask),
-- a list of {from, to, "buttons"} segments (ticks counted from 1 in this run),
-- or function(t, lab) returning buttons or a mask.
local function resolve(src, t)
  local kind = type(src)
  if kind == "nil" then return 0 end
  if kind == "function" then return mask_of(src(t, lab)) end
  if kind == "table" then
    local m = 0
    for i = 1, #src do
      local seg = src[i]
      if t >= seg[1] and t <= (seg[2] or seg[1]) then m = bit.bor(m, mask_of(seg[3])) end
    end
    return m
  end
  return mask_of(src)
end

------------------------------------------------------------------ logging

local COLS = "t in0 cm0 x0 y0 vx0 vy0 st0 tm0 an0 sp0 f0 sw0 jb0 ab0 co0 rm0 in1 cm1 x1 y1 vx1 vy1 st1 tm1 an1 sp1 f1 sw1 jb1 ab1 co1 rm1"
local scratch = { {}, {} }

local function player_cells(i, mask)
  local ptr = lab.ptr(i)
  if ptr == 0 then return ("%02x - - - - - - - - - - - - - - -"):format(mask) end
  local t = read_thing(ptr, scratch[i + 1])
  return ("%02x %02x %.2f %.2f %.3f %.3f %d %d %.2f %d %d %d %d %d %02x %d"):format(
    mask, t.cmd, t.x, t.y, t.vx, t.vy, t.state, t.timer, t.anim, t.sprite, t.facing, t.sword and 1 or 0,
    t.jump_buf, t.attack_buf, t.col, t.room)
end

local prev_bytes = { ffi.new("uint8_t[?]", THING_SIZE), ffi.new("uint8_t[?]", THING_SIZE) }
local function raw_diff(t)
  for i = 0, 1 do
    local ptr = lab.ptr(i)
    if ptr ~= 0 then
      local now, old, parts = u8(ptr), prev_bytes[i + 1], {}
      for o = 0, THING_SIZE - 1 do
        if now[o] ~= old[o] then
          if o < 0x24 or o > 0x3B then parts[#parts + 1] = ("%02x:%02x>%02x"):format(o, old[o], now[o]) end
          old[o] = now[o]
        end
      end
      if #parts > 0 then emit(("D %d p%d %s"):format(t, i, table.concat(parts, " "))) end
    end
  end
end

local function log_globals(t)
  local s0, s1 = lab.scores()
  local cx, cy = lab.camera()
  emit(("G %d leader=%s room=%d score=%d-%d cam=%.1f,%.1f"):format(
    t, tostring(lab.leader()), lab.active_room(), s0, s1, cx, cy))
end

local function log_things(t)
  for _, th in ipairs(lab.things()) do
    emit(("H %d s%d ty%d %.2f %.2f %.3f %.3f st%d fl%02x sp%d rm%d"):format(
      t, th.slot, th.type, th.x, th.y, th.vx, th.vy, th.state, u8(th.ptr)[0x80], th.sprite, th.room))
  end
end

-- Start a named section in the output (the column header is repeated).
function lab.section(name)
  emit("## " .. name)
  emit("#cols " .. COLS)
end
function lab.note(text) emit("# " .. tostring(text)) end


------------------------------------------------------------------ events

-- A compact log: one E row per tick on which something changed. Watched per
-- player: state id, sword, ground / ceiling / wall contact, facing, room, HP,
-- invulnerability timer and freeze counter starting or ending, wall-jump count;
-- loose things appearing and disappearing; leader, active room, scores, the end
-- countdown starting. lab.last_events holds the same as a list of
-- { t =, who = "p0" | "p1" | "thing" | "game", what =, from =, to =, ... }.
local WATCH = {
  { "st", function(b, p) return b[0x78] end },
  { "sw", function(b, p) return b[0x11] == 0 and 1 or 0 end },
  { "gnd", function(b, p) return bit.band(b[0xAD], 1) end },
  { "ceil", function(b, p) return bit.band(b[0xAD], 2) ~= 0 and 1 or 0 end },
  { "wall", function(b, p) return bit.rshift(bit.band(b[0xAD], 12), 2) end },   -- 1 right, 2 left
  { "face", function(b, p) return ffi.cast(I8, p)[0x98] end },
  { "room", function(b, p) return ffi.cast(I8, p)[0x9B] end },
  { "hp", function(b, p) return ffi.cast(I8, p)[0x9A] end },
  { "inv", function(b, p) return b[0x7C] ~= 0 and 1 or 0 end },
  { "frz", function(b, p) return b[0x0D] ~= 0 and 1 or 0 end },
  { "wj", function(b, p) return b[0x90] end },
}
local ev_prev = { {}, {}, things = {}, game = {} }

local function ev_scan(t, list, first)
  local parts
  local function add(who, what, from, to, extra)
    if first then return end
    local e = { t = t, who = who, what = what, from = from, to = to }
    if extra then for k, v in pairs(extra) do e[k] = v end end
    list[#list + 1] = e
    parts = parts or {}
    parts[#parts + 1] = extra and extra.text or ("%s %s %s>%s"):format(who, what, tostring(from), tostring(to))
  end
  for i = 0, 1 do
    local ptr, prev = lab.ptr(i), ev_prev[i + 1]
    if ptr ~= 0 then
      local b = u8(ptr)
      local dead = b[0x78] == 8 or b[0x78] == 9          -- a corpse's contact flags flicker: not news
      for w = 1, #WATCH do
        local name, v = WATCH[w][1], WATCH[w][2](b, ptr)
        if prev[name] ~= v then
          if not (dead and (name == "gnd" or name == "ceil" or name == "wall")) then add("p" .. i, name, prev[name], v) end
          prev[name] = v
        end
      end
    end
  end
  local seen, p0, p1 = {}, lab.ptr(0), lab.ptr(1)
  for slot = 0, THING_SLOTS - 1 do
    local ptr = ADDR_THINGS + slot * THING_SIZE
    local b = u8(ptr)
    if b[0] ~= 0 and ptr ~= p0 and ptr ~= p1 then
      seen[slot] = true
      local key = b[1] * 256 + b[0x78]
      local old = ev_prev.things[slot]
      if old == nil then
        local x, y, vx, vy = f32(ptr + 0x24)[0], f32(ptr + 0x28)[0], f32(ptr + 0x34)[0], f32(ptr + 0x38)[0]
        add("thing", "new", nil, slot, { slot = slot, type = b[1], x = x, y = y, vx = vx, vy = vy,
          text = ("thing+ s%d ty%d %.1f,%.1f v%.2f,%.2f"):format(slot, b[1], x, y, vx, vy) })
      elseif old ~= key then
        add("thing", "state", old % 256, b[0x78], { slot = slot, type = b[1],
          text = ("thing s%d ty%d st %d>%d"):format(slot, b[1], old % 256, b[0x78]) })
      end
      ev_prev.things[slot] = key
    end
  end
  for slot, key in pairs(ev_prev.things) do
    if not seen[slot] then
      add("thing", "gone", slot, nil, { slot = slot, type = math.floor(key / 256),
        text = ("thing- s%d ty%d"):format(slot, math.floor(key / 256)) })
      ev_prev.things[slot] = nil
    end
  end
  local g = ev_prev.game
  local s0, s1 = lab.scores()
  local now = { leader = lab.leader() or -1, aroom = lab.active_room(), score0 = s0, score1 = s1,
    ending = i32(0x542044)[0] ~= 0 and 1 or 0 }
  for name, v in pairs(now) do
    if g[name] ~= v then add("game", name, g[name], v) g[name] = v end
  end
  return parts
end

-- Print a table: fn(row, col) -> cell text (or a value). rows / cols are lists.
-- Lines start with "T " so they are easy to grep; cells that differ from the cell
-- to their left are what to look at.
function lab.table(title, rows, cols, fn, opts)
  opts = opts or {}
  local width = opts.width or 0
  local cells = {}
  for r = 1, #rows do
    cells[r] = {}
    for c = 1, #cols do
      local v = fn(rows[r], cols[c], r, c)
      v = v == nil and "-" or tostring(v)
      cells[r][c] = v
      if #v > width then width = #v end
    end
  end
  for c = 1, #cols do width = math.max(width, #tostring(cols[c])) end
  local head = 0
  for r = 1, #rows do head = math.max(head, #tostring(rows[r])) end
  head = math.max(head, #(opts.corner or ""))
  local fmt, hfmt = "%-" .. width .. "s", "%-" .. head .. "s"
  emit("T == " .. title)
  local line = { hfmt:format(opts.corner or "") }
  for c = 1, #cols do line[#line + 1] = fmt:format(tostring(cols[c])) end
  emit("T " .. table.concat(line, " | "))
  for r = 1, #rows do
    line = { hfmt:format(tostring(rows[r])) }
    for c = 1, #cols do line[#line + 1] = fmt:format(cells[r][c]) end
    emit("T " .. table.concat(line, " | "))
  end
  return cells
end

-- A list of numbers from a to b in steps of `step` (default 1).
function lab.range(a, b, step)
  local l = {}
  for v = a, b, step or 1 do l[#l + 1] = v end
  return l
end

-- One short word for a player's situation: "dead", "armed/st1", "unarmed/st0/air".
function lab.brief(i)
  local p = lab.p(i)
  if not p then return "none" end
  if p.dead then return "dead" end
  return ("%s/st%d%s"):format(p.sword and "armed" or "unarmed", p.state, p.grounded and "" or "/air")
end

-- The first event in lab.last_events matching who / what (/ to), or nil.
function lab.find_event(who, what, to)
  for _, e in ipairs(lab.last_events or {}) do
    if (who == nil or e.who == who) and (what == nil or e.what == what) and (to == nil or e.to == to) then return e end
  end
  return nil
end

------------------------------------------------------------------ running

local realtime = false

-- Advance n ticks. in0 / in1 are input sources for the two players.
-- opts: log=false (no rows), raw=true (byte changes in the player structs),
--       things=true (loose things each tick), globals=true (leader, room, scores, camera),
--       events=true (E rows: only what changed, see above; "quiet" collects them in
--       lab.last_events without printing),
--       stop=function(t, lab) -> true to end early,
--       each=function(t, lab) called after every tick.
-- Returns the number of ticks run.
function lab.run(n, in0, in1, opts)
  opts = opts or {}
  local log = lab.logging and opts.log ~= false
  if opts.raw then
    for i = 0, 1 do
      local ptr = lab.ptr(i)
      if ptr ~= 0 then ffi.copy(prev_bytes[i + 1], u8(ptr), THING_SIZE) end
    end
  end
  local events = opts.events and {} or nil
  if events then
    ev_prev = { {}, {}, things = {}, game = {} }
    ev_scan(0, events, true)
    lab.last_events = events
  end
  for t = 1, n do
    local m0, m1 = resolve(in0, t), resolve(in1, t)
    game.set_input(0, m0, 1, true)
    game.set_input(1, m1, 1, true)
    if realtime then
      coroutine.yield("tick")
    else
      local ok, ran = game.simulate_ticks(1, 1)      -- arg 1: the game polls inputs (0 = no input)
      if not ok then error("simulate_ticks failed: " .. tostring(ran), 2) end
    end
    lab.tick = lab.tick + 1
    if log then emit(("R %d %s %s"):format(t, player_cells(0, m0), player_cells(1, m1))) end
    if events then
      local parts = ev_scan(t, events, false)
      if parts and opts.events ~= "quiet" and lab.logging then emit(("E %d %s"):format(t, table.concat(parts, " | "))) end
    end
    if opts.raw then raw_diff(t) end
    if opts.things then log_things(t) end
    if opts.globals then log_globals(t) end
    if opts.each then opts.each(t, lab) end
    if opts.stop and opts.stop(t, lab) then return t end
    if not realtime and os.clock() > budget_until then coroutine.yield() end
  end
  return n
end

-- Like lab.run but one tick per real game tick, so the screen shows it.
function lab.show(n, in0, in1, opts)
  realtime = true
  local ran = lab.run(n, in0, in1, opts)
  realtime = false
  return ran
end

-- Freeze the game and ask tools/lab/run.sh for a screenshot called `name`.
function lab.shot(name)
  local request = mod.get_path("shot_request.txt")
  local f = assert(io.open(request, "w"))
  f:write(name, "\n")
  f:close()
  out:flush()
  local waited = 0
  repeat
    coroutine.yield()
    waited = waited + 1
    local still = io.open(request, "r")
    if still then still:close() end
  until not still or waited > 600
end

------------------------------------------------------------------ driver

local frames, ticks, phase, co = 0, 0, "menu", nil

local function finish(message)
  emit(message)
  out:flush()
  out:close()
  phase = "done"
  local f = io.open(mod.get_path("lab_done.txt"), "w")
  if f then f:write(message, "\n") f:close() end
  mod.log("lab: " .. message)
end

mod.on_frame(function()
  frames = frames + 1
  if phase == "menu" and frames == settings.start_frame then
    game.set_map_selector(settings.map)
    mod.log(("lab: start_match(%d) -> %s"):format(settings.map, tostring(game.start_match(settings.map))))
    phase = "starting"
  end
end)

mod.on_tick(function()
  if phase == "done" or mod.ui.state_name() ~= "game" then return end
  ticks = ticks + 1
  if phase == "starting" then
    if lab.ptr(0) == 0 or lab.ptr(1) == 0 or ticks < settings.wait_ticks then return end
    game.block_raw_input(0, true)
    game.block_raw_input(1, true)
    if settings.mute then pcall(function() mod.audio.set_sfx_volume(0) end) end
    -- Skip the countdown (inputs are not read during it), let both players land,
    -- then make the starting point the same on every launch.
    local skipped = 0
    while (i32(0x542048)[0] ~= 0 or skipped < settings.settle_ticks) and skipped < 2000 do
      game.set_input(0, 0, 1, true)
      game.set_input(1, 0, 1, true)
      game.simulate_ticks(1, 1)
      skipped = skipped + 1
    end
    if settings.seed then
      game.set_rng_seed(settings.seed)
      ffi.cast(U32, 0x496DA0)[0] = settings.seed                 -- the second generator (cosmetics)
      game.set_native_tick(1000)                                 -- the game clock animations read
    end
    for i = 0, 1 do f32(lab.ptr(i) + 0x94)[0] = 0 end           -- idle sway starts at a random phase
    lab.base = lab.save()
    emit(("# lab ready after %d ticks, state blob %d bytes"):format(skipped, #lab.base))
    co = coroutine.create(function() script(lab) end)
    phase = "running"
  end
  budget_until = os.clock() + 0.05
  local ok, what = coroutine.resume(co)
  if not ok then
    finish("## ERROR " .. tostring(what) .. "\n" .. debug.traceback(co))
  elseif coroutine.status(co) == "dead" then
    finish("## DONE")
  end
  if what ~= "tick" then game.block_next_tick(true) end
end)
