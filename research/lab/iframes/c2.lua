-- session 2 helpers (iframes area). Geometry maps in maps/geo_*: centre room x 1056..1584.
local C = {}
local lab

C.ST = {
  [0x428550] = "stance", [0x428ab0] = "run", [0x428f80] = "jump", [0x4262b0] = "duck", [0x41e4a0] = "punch",
  [0x424680] = "kick", [0x4272f0] = "stab", [0x427000] = "throw", [0x427ca0] = "stun", [0x41f5f0] = "dead",
  [0x421d50] = "eggnogg", [0x41dea0] = "nothing",
}
function C.init(l) lab = l end
function C.sp(i) return lab.peek(i, 0x158, "u32") end
function C.stname(i) return C.ST[C.sp(i)] or ("%x"):format(C.sp(i)) end
function C.hp(i) return lab.peek(i, 0x9A, "i8") end
function C.inv(i) return lab.peek(i, 0x7C, "i32") end
function C.frz(i) return lab.peek(i, 0x0D, "i8") end
function C.recoil(i) return lab.peek(i, 0x99, "i8") end
function C.freeze() return lab.peek(0x542070, 0, "i32") end

-- top of the floor under x (scanning up from the main floor at y 143)
function C.surface(x)
  local y = 143
  while y > 34 and lab.solid(x, y) do y = y - 1 end
  return y
end
function C.put(i, x, facing, sword)
  lab.place(i, { x = x, from_y = C.surface(x) - 1, facing = facing, sword = sword })
end

-- run a trial and classify it from victim v's point of view (attacker a)
-- returns char, info table {kd = victim death tick, ad = attacker death tick, ...}
function C.trial(n, a, v, ina, inv_, opts)
  opts = opts or {}
  local r = {}
  local hp0 = { [a] = C.hp(a), [v] = C.hp(v) }
  local sw0 = { [a] = lab.p(a).sword, [v] = lab.p(v).sword }
  local in0 = (a == 0) and ina or inv_
  local in1 = (a == 1) and ina or inv_
  lab.run(n, in0, in1, { log = opts.log or false, events = opts.events, stop = opts.stop,
    each = function(t, l)
      local pv, pa = lab.p(v), lab.p(a)
      if pv.dead and not r.kd then r.kd = t end
      if pa.dead and not r.ad then r.ad = t end
      if C.hp(v) < hp0[v] and not r.vh then r.vh = t; r.vdmg = hp0[v] - C.hp(v) end
      if C.hp(a) < hp0[a] and not r.ah then r.ah = t end
      if sw0[v] and not pv.sword and not pv.dead and not r.vdis then r.vdis = t end
      if sw0[a] and not pa.sword and not pa.dead and not r.adis then r.adis = t end
      if C.sp(v) == 0x427ca0 and not r.vst then r.vst = t end
      if C.sp(a) == 0x427ca0 and not r.ast then r.ast = t end
      if C.recoil(v) < 0 and not r.vb then r.vb = t end
      if opts.each then opts.each(t, l, r) end
    end })
  local ch
  if r.kd and r.ad then ch = "X"
  elseif r.kd then ch = "K"
  elseif r.ad then ch = "R"
  elseif r.vdis and not opts.throw then ch = "D"
  elseif r.vh then ch = "H"
  elseif r.vst then ch = "S"
  elseif r.ah then ch = "h"
  elseif r.adis and not opts.throw then ch = "d"
  elseif r.ast then ch = "s"
  elseif r.vb then ch = "B"
  else ch = "." end
  return ch, r
end

-- compact range string of numbers
function C.rng(list)
  if #list == 0 then return "-" end
  table.sort(list)
  return (list[1] == list[#list]) and tostring(list[1]) or (list[1] .. ".." .. list[#list])
end

function C.dir(f) return f > 0 and "right" or "left" end
-- substitute @ (toward) and ~ (away) in an input spec for a player facing f
function C.subst(inp, f)
  local function s(str) return (str:gsub("@", C.dir(f)):gsub("~", C.dir(-f))) end
  if inp == nil then return nil end
  if type(inp) == "string" then return s(inp) end
  if type(inp) == "function" then return function(t, l) local o = inp(t, l); return o and s(o) end end
  local out = {}
  for _, seg in ipairs(inp) do out[#out + 1] = { seg[1], seg[2], s(seg[3]) } end
  return out
end

return C
