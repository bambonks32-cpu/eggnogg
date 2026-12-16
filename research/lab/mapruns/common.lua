-- Shared helpers for the map-run (speedrun) experiments.
local C = {}
local PRIV = "Z:\\tmp\\claude-0\\-home-user-eggnogg\\3ee48153-4d43-5b06-8e6e-24cc9bd4dadc\\scratchpad\\lab\\mapruns\\private\\"
C.PRIV = PRIV

local lab_ref
function C.bind(lab) lab_ref = lab end

-- tile id at pixel (x, y), or nil outside the map
function C.tile(lab, x, y)
  local ffi = lab.ffi
  C._mct = C._mct or ffi.cast("uint8_t* (__cdecl *)(float, float)", 0x434B30)
  local p = C._mct(x, y)
  if p == nil then return nil end
  return p[0]
end
function C.tinfo(lab, id)
  local info = 0x55AB44 + id * 0x2C
  return lab.peek(info, 2, "u8"), lab.peek(info, 4, "u8")
end

function C.rules(lab)
  local ffi = lab.ffi
  local np = lab.peek(0x54A368, 0, "u32")
  local name = np ~= 0 and ffi.string(ffi.cast("const char*", np)) or "?"
  return {
    name = name, W = lab.peek(0x54A200, 0, "i32"), H = lab.peek(0x54A204, 0, "i32"),
    roomdefs = lab.peek(0x54A360, 0, "i32"), karate = lab.peek(0x55A2F8, 0, "i32"),
    gofix = lab.peek(0x55A2FC, 0, "i32"), roundany = lab.peek(0x55A304, 0, "i32"),
    target = lab.peek(0x55A30C, 0, "i32"), armedlim = lab.peek(0x55A310, 0, "i32"),
    sel = lab.peek(0x55A2F4, 0, "i32"),
  }
end

-- Start of a run: back to the base state (countdown already at 0), poke the countdown to 1 so
-- that tick 1 of the next lab.run is exactly the game's first live tick (countdown 1 -> 0, inputs read).
-- opts.seed: RNG seed (both generators); opts.cpu: make player 1 the built-in CPU.
function C.start(lab, opts)
  opts = opts or {}
  lab.reset()
  lab.poke(0x542048, 0, "i32", 1)
  if opts.seed then
    mod.game.set_rng_seed(opts.seed)
    lab.poke(0x496DA0, 0, "u32", opts.seed)
  end
  lab.poke(0x55A184, 0, "i32", opts.cpu and 1 or 0)
  lab.poke(0x55A180, 0, "i32", 0)
end

-- Run a policy until the end countdown starts (or max ticks / runner stuck).
-- policy(t, lab, st) -> buttons for P0; opp: nil (idle) or function for P1.
-- Returns st: { t_end, cross = {tick per room entered}, deaths0, deaths1 (tick lists), ... }
function C.play(lab, policy, opp, opts)
  opts = opts or {}
  local st = opts.st or { cross = {}, rooms = {}, d0 = {}, d1 = {}, kills = 0, room0 = lab.active_room() }
  local t0 = opts.t0 or 0
  local last_room = lab.active_room()
  local was0, was1 = lab.p(0).state == 8, lab.p(1).state == 8
  local maxt = opts.max or 6000
  local oppf = opp
  if type(opp) == "function" then oppf = function(t) return opp(t0 + t, lab, st) end end
  -- A frame may be drawn between two ticks (the lab yields on a wall-clock budget) and drawing can
  -- draw random numbers: put the generator back to where the last tick left it before each tick.
  local rng = lab.peek(0x496DA0, 0, "u32")
  local ran = lab.run(maxt, function(t)
      if not C.no_rng_guard then lab.poke(0x496DA0, 0, "u32", rng) end
      return policy(t0 + t, lab, st)
    end, oppf, { log = opts.log or false,
    each = function(t)
      rng = lab.peek(0x496DA0, 0, "u32")
      local T = t0 + t
      local r = lab.active_room()
      if r ~= last_room then
        st.cross[#st.cross + 1] = T; st.rooms[#st.rooms + 1] = r; last_room = r
        if opts.on_cross then opts.on_cross(T, r, st) end
      end
      local p0, p1 = lab.p(0), lab.p(1)
      if p0.state == 8 and not was0 then st.d0[#st.d0 + 1] = T end
      if p1.state == 8 and not was1 then st.d1[#st.d1 + 1] = T end
      was0, was1 = p0.state == 8, p1.state == 8
      if not st.t_end and lab.peek(0x542044, 0, "i32") ~= 0 then st.t_end = T end
      if p0.state ~= 8 and p0.x > (st.progress or 0) then st.progress = p0.x end
      if opts.each then opts.each(T, lab, st) end
    end,
    stop = function(t)
      if st.t_end then return true end
      if #st.d0 > 0 and not opts.allow_death then return true end
      if opts.stop and opts.stop(t0 + t, lab, st) then return true end
      return false
    end })
  st.ran = ran
  st.t_last = t0 + ran
  return st
end

function C.copy_st(st)
  local c = {}
  for k, v in pairs(st) do
    if type(v) == "table" and k ~= "ex" then local l = {} for i, w in ipairs(v) do l[i] = w end c[k] = l else c[k] = v end
  end
  return c
end

-- Terrain tests: P0 becomes leader (P1 killed by the lab, then parked by B.park every tick) and is
-- put at x (on the floor there, or at y) in its room; vx optional.
function C.teleport(lab, x, y, vx)
  if lab.leader() ~= 0 then lab.kill(1) end
  local room = math.floor(x / 528)
  lab.poke(0, 0x9B, "i8", room)
  lab.poke(0x541E08, 0, "i32", room)
  lab.place(0, { x = x, y = y, vx = vx or 0, facing = 1 })
  lab.poke(0, 0x9B, "i8", room)
end

function C.fmt_splits(st)
  local parts = {}
  for i, t in ipairs(st.cross) do parts[#parts + 1] = ("r%d@%d"):format(st.rooms[i], t) end
  return table.concat(parts, " ")
end
function C.list(l) local p = {} for i, v in ipairs(l) do p[i] = tostring(v) end return table.concat(p, ",") end

return C
