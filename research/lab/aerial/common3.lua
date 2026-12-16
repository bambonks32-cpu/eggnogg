-- aerial session 2 helpers: runtime geometry on maps/blank24, rng guard, trial wrapper, setups
-- blank24: centre room x 528..1056, 24 rows of 16 px, floor top y = 352 (feet rest at 351.85)
local ffi = require("ffi")
local G = {}
local lab, C, A
function G.setup(l)
  lab = l
  C = lab.include("common"); C.setup(l)
  A = lab.include("common2"); A.setup(l, C)
  G.C, G.A = C, A
  return G, C, A
end
local mct = ffi.cast("uint8_t*(__cdecl*)(float,float)", 0x434b30)
G.RX0, G.FLOOR, G.FY = 528, 352, 351.85
G.SOLID, G.EMPTY, G.WATER = 1, 20, 0x0f
function G.cx(c) return 528 + 16 * c end
function G.tile(x, y, id) local p = mct(x, y); if p ~= nil then p[0] = id end end
function G.gettile(x, y) local p = mct(x, y); if p ~= nil then return p[0] end end
function G.box(c0, c1, r0, r1, id)
  for c = c0, c1 do for r = r0, r1 do G.tile(528 + 16 * c + 8, 16 * r + 8, id or 1) end end
end
-- one-tile-thick platform whose top is h tiles above the floor (top y = 352 - 16h)
function G.plat(c0, c1, h) G.box(c0, c1, 22 - h, 22 - h) end
-- wall standing on the floor, h tiles high
function G.wall(c0, c1, h) G.box(c0, c1, 22 - h, 21) end
-- ceiling slab leaving h free tiles above the floor
function G.ceil(c0, c1, h) G.box(c0, c1, 21 - h, 21 - h) end

-- input source -> buttons string
local function res(src, t)
  if src == nil then return "" end
  local ty = type(src)
  if ty == "string" then return src end
  if ty == "function" then return src(t, lab) or "" end
  local s = {}
  for _, seg in ipairs(src) do if t >= seg[1] and t <= seg[2] then s[#s + 1] = seg[3] end end
  return table.concat(s, "+")
end
G.res = res
-- trial with the rng guard (frames drawn between ticks draw from 0x496DA0: put it back before each tick)
local RNG = 0x496DA0
function G.trial(n, in0, in1, opt)
  opt = opt or {}
  local rng = lab.peek(RNG, 0, "u32")
  local oe = opt.each
  local o2 = {}
  for k, v in pairs(opt) do o2[k] = v end
  o2.each = function(t, info) rng = lab.peek(RNG, 0, "u32"); if oe then oe(t, info) end end
  return A.trial(n, function(t) lab.poke(RNG, 0, "u32", rng); return res(in0, t) end, in1, o2)
end
-- plain guarded run
function G.run(n, in0, in1, opt)
  opt = opt or {}
  local rng = lab.peek(RNG, 0, "u32")
  local oe = opt.each
  local o2 = { log = opt.log or false, stop = opt.stop, events = opt.events }
  o2.each = function(t, l) rng = lab.peek(RNG, 0, "u32"); if oe then oe(t, l) end end
  return lab.run(n, function(t) lab.poke(RNG, 0, "u32", rng); return res(in0, t) end, in1, o2)
end
function G.squashed(i) return C.st(i) == "duck" and C.b(i, 0x88) == 2 end
function G.join(...)
  local t = {}
  for _, s in ipairs({ ... }) do if s and s ~= "" then t[#t + 1] = s end end
  return table.concat(t, "+")
end
-- actionable: stance/run/jump(grounded or air without lock)
function G.free(i)
  local s = C.st(i)
  return s == "stance" or s == "run" or s == "jump"
end
return G
