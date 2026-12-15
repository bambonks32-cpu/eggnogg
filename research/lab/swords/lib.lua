-- helper library for the sword-duel experiments
local L = {}
local STATES = {
  [0x428550] = "stance", [0x428ab0] = "run", [0x428f80] = "jump", [0x4262b0] = "duck",
  [0x41e4a0] = "punch", [0x424680] = "kick", [0x4272f0] = "stab", [0x427000] = "throw",
  [0x427ca0] = "stun", [0x41f5f0] = "dead", [0x421d50] = "eggnogg", [0x41dea0] = "nothing",
}
L.STATES = STATES
function L.setup(lab) L.lab = lab end
function L.st(i) local v = L.lab.peek(i, 0x158, "u32"); return STATES[v] or ("%x"):format(v) end
function L.f(i, o) return L.lab.peek(i, o, "f32") end
function L.b(i, o) return L.lab.peek(i, o, "u8") end
function L.sb(i, o) return L.lab.peek(i, o, "i8") end
function L.u(i, o) return L.lab.peek(i, o, "u32") end
function L.hp(i) return L.lab.peek(i, 0x9A, "i8") end
function L.dead(i) return L.st(i) == "dead" or L.lab.peek(i, 0x18, "i32") ~= 0 end
function L.freeze() return L.lab.peek(0x542070, 0, "i32") end
-- compact per-player description
function L.desc(i)
  local lab = L.lab
  local p = lab.p(i)
  return ("%s x=%.2f y=%.2f vx=%.2f sp=%d f=%d sw=%d c0=%.1f b0=%.2f hand=(%.1f,%.1f) tip=(%.1f,%.1f) a80=%x ev70=%x r99=%d hp=%d d=%d")
    :format(L.st(i), p.x, p.y, p.vx, p.sprite, p.facing, p.sword and 1 or 0, L.f(i, 0xc0), L.f(i, 0xb0),
      L.f(i, 0x54), L.f(i, 0x58), L.f(i, 0x5c), L.f(i, 0x60), L.u(i, 0x80), L.u(i, 0x70), L.sb(i, 0x99), L.hp(i),
      L.dead(i) and 1 or 0)
end
-- standard duel set-up: p0 at x0 facing right, p1 at x0+gap facing left, both armed, settled
function L.duel(gap, opts)
  local lab = L.lab
  opts = opts or {}
  lab.reset()
  local x0 = opts.x0 or 760
  lab.place(0, { x = x0, y = opts.y or 143.85, facing = 1, sword = opts.s0 ~= false })
  lab.place(1, { x = x0 + gap, y = opts.y or 143.85, facing = -1, sword = opts.s1 ~= false })
  lab.run(opts.settle or 20, opts.pre0, opts.pre1, { log = false })
end
-- run n ticks quietly, record first tick each player died; returns table
function L.go(n, in0, in1, opts)
  local lab = L.lab
  opts = opts or {}
  local r = { d0 = nil, d1 = nil, log = {} }
  local each = opts.each
  lab.run(n, in0, in1, { log = opts.log or false, each = function(t, lab)
    if not r.d0 and L.dead(0) then r.d0 = t end
    if not r.d1 and L.dead(1) then r.d1 = t end
    if opts.trace then r.log[#r.log + 1] = ("t%d | %s || %s"):format(t, L.desc(0), L.desc(1)) end
    if each then each(t, lab, r) end
  end })
  return r
end
function L.dump(r) for _, s in ipairs(r.log) do L.lab.note(s) end end
return L
