-- shared helpers for pickup experiments
local C = {}
local F = string.format
C.F = F

function C.swords(lab)
  local l = {}
  for _, th in ipairs(lab.things()) do if th.type == 2 then l[#l + 1] = th end end
  return l
end

function C.sread(lab, ptr)
  return { x = lab.peek(ptr, 0x24, "f32"), y = lab.peek(ptr, 0x28, "f32"),
    vx = lab.peek(ptr, 0x34, "f32"), vy = lab.peek(ptr, 0x38, "f32"),
    cd = lab.peek(ptr, 0x89, "u8"), lie = lab.peek(ptr, 0x02, "i8"), active = lab.peek(ptr, 0, "u8"),
    ty = lab.peek(ptr, 1, "u8"), f88 = lab.peek(ptr, 0x88, "u8") }
end

function C.clear_swords(lab)
  for _, s in ipairs(C.swords(lab)) do lab.poke(s.ptr, 0, "u8", 0) end
end

-- spawn a sword with a chosen harmless timer; prev pos set to pos
function C.spawn(lab, x, y, vx, vy, cd, owner)
  local a = lab.spawn_sword(x, y, vx or 0, vy or 0, owner or 1)
  if not a then return nil end
  lab.poke(a, 0x2C, "f32", x); lab.poke(a, 0x30, "f32", y)
  lab.poke(a, 0x89, "u8", cd or 0)
  return a
end

-- a sword lying on the floor at x (settled by simulation, players frozen away)
function C.rest_sword(lab, x, y0)
  local a = C.spawn(lab, x, (y0 or 143.85) - 4, 0, 0, 0)
  return a
end

-- park player 1 far away, unarmed or armed
function C.park(lab, i, x, armed)
  lab.place(i, { x = x, facing = -1, sword = armed })
end

function C.god(lab, i, n) lab.poke(i, 0x7C, "u8", n or 200) end

-- run n ticks without logging, collecting events quietly
function C.q(lab, n, a, b, opts)
  opts = opts or {}
  opts.log = false
  return lab.run(n, a, b, opts)
end

-- run until player i armed (or n ticks); returns tick armed or nil
function C.until_armed(lab, i, n, a, b, extra)
  local got
  lab.run(n, a, b, { log = false, stop = function(t, lab)
    if extra then extra(t, lab) end
    if lab.p(i).sword then got = t; return true end
  end })
  return got
end

function C.dump(lab, ptr)
  local s = C.sread(lab, ptr)
  return F("x=%.2f y=%.2f v=(%.3f,%.3f) cd=%d lie=%d f88=%d act=%d", s.x, s.y, s.vx, s.vy, s.cd, s.lie, s.f88, s.active)
end

function C.pstr(p)
  return F("x=%.2f y=%.2f v=(%.3f,%.3f) st=%d tm=%d sp=%d sw=%s f=%d", p.x, p.y, p.vx, p.vy, p.state, p.timer, p.sprite, tostring(p.sword), p.facing)
end

local SN = { [0x428550] = "stance", [0x428ab0] = "run", [0x428f80] = "jump", [0x4262b0] = "duck",
  [0x41e4a0] = "punch", [0x424680] = "kick", [0x4272f0] = "stab", [0x427000] = "throw", [0x427ca0] = "stun",
  [0x41f5f0] = "dead", [0x421d50] = "eggnogg", [0x41dea0] = "nothing" }
C.SN = SN
function C.sname(lab, i)
  local v = lab.peek(i, 0x158, "u32")
  return SN[v] or string.format("%x", v)
end
-- reset and re-pin the second RNG (lab.reset does not restore it)
function C.reset(lab)
  lab.reset()
  lab.poke(0x496DA0, 0, "u32", 12345)
end
-- a floating sword (gravity off) at x,y
function C.float(lab, x, y, vx, vy, cd)
  local a = C.spawn(lab, x, y, vx or 0, vy or 0, cd or 0)
  lab.poke(a, 0x13, "u8", 1)
  return a
end
-- a sword already lying at floor under x (floor surface y0 = feet y)
function C.lying(lab, x, feet)
  local a = C.spawn(lab, x, (feet or 143.85) + 6.08, 0, 0, 0)
  lab.poke(a, 0x02, "i8", -2)
  return a
end
return C
