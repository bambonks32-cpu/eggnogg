-- shared helpers for the sword-duel experiments (v2)
local C = {}
local STATES = {
  [0x428550] = "stance", [0x428ab0] = "run", [0x428f80] = "jump", [0x4262b0] = "duck",
  [0x41e4a0] = "punch", [0x424680] = "kick", [0x4272f0] = "stab", [0x427000] = "throw",
  [0x427ca0] = "stun", [0x41f5f0] = "dead", [0x421d50] = "eggnogg", [0x41dea0] = "nothing",
}
local SHORT = { stance="S", run="R", jump="J", duck="D", punch="P", kick="K", stab="T", throw="W", stun="U", dead="X" }
C.STATES = STATES
local lab
function C.setup(l) lab = l; C.lab = l end
function C.st(i) local v = lab.peek(i, 0x158, "u32"); return STATES[v] or ("%x"):format(v) end
function C.sh(i) local s = C.st(i); return SHORT[s] or "?" end
function C.f(i, o) return lab.peek(i, o, "f32") end
function C.b(i, o) return lab.peek(i, o, "u8") end
function C.sb(i, o) return lab.peek(i, o, "i8") end
function C.u(i, o) return lab.peek(i, o, "u32") end
function C.hp(i) return lab.peek(i, 0x9A, "i8") end
function C.dead(i) local s = lab.peek(i, 0x78, "u8"); return s == 8 or s == 9 or lab.peek(i, 0x18, "i32") ~= 0 or C.st(i) == "dead" end
function C.armed(i) return lab.peek(i, 0x11, "u8") == 0 end
function C.guard(i) return C.f(i, 0xc0) end
function C.tip(i) return C.f(i, 0x5c), C.f(i, 0x60) end
function C.hand(i) return C.f(i, 0x54), C.f(i, 0x58) end
function C.flags(i) return C.u(i, 0x80) end
function C.ev(i) return C.u(i, 0x70) end
function C.timer(i) return C.u(i, 0x8c) end
function C.cnt(i) return C.b(i, 0x89) end
function C.recoil(i) return C.sb(i, 0x99) end
function C.freeze() return lab.peek(0x542070, 0, "i32") end
function C.loose_swords()
  local r = {}
  for _, th in ipairs(lab.things()) do if th.type == 2 then r[#r + 1] = th end end
  return r
end
function C.desc(i)
  local p = lab.p(i)
  local tx, ty = C.tip(i)
  return ("%s x=%.2f y=%.2f vx=%.2f vy=%.2f f=%d sw=%d g=%.1f tip=(%.1f,%.1f) fl=%x ev=%x c89=%d tm=%d r99=%d hp=%d")
    :format(C.st(i), p.x, p.y, p.vx, p.vy, p.facing, C.armed(i) and 1 or 0, C.guard(i), tx, ty, C.flags(i), C.ev(i),
      C.cnt(i), C.timer(i), C.recoil(i), C.hp(i))
end
-- standard duel: p0 at x0 facing right, p1 at x0+gap facing left
function C.duel(gap, o)
  o = o or {}
  lab.reset()
  local x0 = o.x0 or 760
  lab.place(0, { x = x0, y = o.y0, facing = o.f0 or 1, sword = o.s0 ~= false })
  lab.place(1, { x = x0 + gap, y = o.y1, facing = o.f1 or -1, sword = o.s1 ~= false })
  lab.run(o.settle or 20, o.pre0, o.pre1, { log = false })
end
-- quiet run with a recorder: first hit (hp drop) and death tick per player, stun spans, disarm ticks, state strings
function C.go(n, in0, in1, o)
  o = o or {}
  local r = { seq0 = {}, seq1 = {}, stun0 = 0, stun1 = 0 }
  local hp0, hp1 = C.hp(0), C.hp(1)
  local a0, a1 = C.armed(0), C.armed(1)
  local c0, c1
  lab.run(n, in0, in1, { log = o.log or false, stop = o.stop, each = function(t)
    if not r.d0 and C.dead(0) then r.d0 = t end
    if not r.d1 and C.dead(1) then r.d1 = t end
    if not r.h0 and C.hp(0) < hp0 then r.h0 = t end
    if not r.h1 and C.hp(1) < hp1 then r.h1 = t end
    if a0 and not r.l0 and not C.armed(0) then r.l0 = t end
    if a1 and not r.l1 and not C.armed(1) then r.l1 = t end
    if C.st(0) == "stun" then r.stun0 = r.stun0 + 1; r.fs0 = r.fs0 or t end
    if C.st(1) == "stun" then r.stun1 = r.stun1 + 1; r.fs1 = r.fs1 or t end
    if bit.band(C.flags(0), 8) ~= 0 and not r.b0 then r.b0 = t end
    if bit.band(C.flags(1), 8) ~= 0 and not r.b1 then r.b1 = t end
    local s0, s1 = C.sh(0), C.sh(1)
    if s0 ~= c0 then c0 = s0; r.seq0[#r.seq0 + 1] = t .. s0 end
    if s1 ~= c1 then c1 = s1; r.seq1[#r.seq1 + 1] = t .. s1 end
    if o.trace then lab.note(("t%d | %s || %s"):format(t, C.desc(0), C.desc(1))) end
    if o.each then o.each(t, r) end
  end })
  return r
end
-- one-word outcome: K<t> p1 died, X<t> p0 died, T<t> both, U0/U1 stun, D0/D1 disarm, b blocked
function C.oc(r)
  local s = ""
  if r.d0 and r.d1 then s = "T" .. r.d0 .. "/" .. r.d1
  elseif r.d1 then s = "K" .. r.d1
  elseif r.d0 then s = "X" .. r.d0 end
  if r.l0 then s = s .. "d0" end
  if r.l1 then s = s .. "d1" end
  if s == "" then
    if r.fs0 then s = "u0" elseif r.fs1 then s = "u1" elseif r.b0 or r.b1 then s = "b" else s = "." end
  end
  return s
end
function C.taps(hold, ticks, btn)
  btn = btn or "attack"
  return function(t)
    local s = type(hold) == "function" and hold(t) or (hold or "")
    for _, k in ipairs(ticks) do if k == t then s = s .. "+" .. btn end end
    return s
  end
end
function C.seq(r, i) return table.concat(i == 1 and r.seq1 or r.seq0, ",") end
return C
