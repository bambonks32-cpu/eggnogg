-- demo helpers (cancel matrix demos)
local D = {}
local LET = {
  [0x428550] = "s", [0x428ab0] = "r", [0x428f80] = "j", [0x4262b0] = "d",
  [0x41e4a0] = "p", [0x424680] = "k", [0x4272f0] = "b", [0x427000] = "t",
  [0x427ca0] = "n", [0x41f5f0] = "X", [0x421d50] = "e", [0x41dea0] = "z",
}
local lab
function D.init(l) lab = l; return D end
function D.let(i) return LET[lab.peek(i, 0x158, "u32")] or "?" end
function D.dead(i) return lab.peek(i, 0x18, "i32") ~= 0 or D.let(i) == "X" end
function D.setup(x0, f0, s0, x1, f1, s1)
  lab.reset()
  lab.place(0, { x = x0, facing = f0, sword = s0 })
  lab.place(1, { x = x1, facing = f1, sword = s1 })
  lab.run(20, nil, nil, { log = false })
end
-- run n ticks with inputs, return list of per-tick {l, tm, vx, sub, g}
function D.rec(n, in0, in1, i)
  i = i or 0
  local out = {}
  lab.run(n, in0, in1, { log = false, each = function(t)
    out[t] = { l = D.let(i), tm = lab.peek(i, 0x8C, "u32"), vx = lab.peek(i, 0x34, "f32"), sub = lab.peek(i, 0x88, "u8"),
      g = lab.peek(i, 0xC0, "f32"), sw = lab.peek(i, 0x11, "u8") == 0, dead = D.dead(i), od = D.dead(1 - i),
      y = lab.peek(i, 0x28, "f32"), x = lab.peek(i, 0x24, "f32") }
  end })
  return out
end
-- first tick >= from where cond(rec) holds
function D.first(r, cond, from)
  for t = from or 1, #r do if cond(r[t], t) then return t end end
  return nil
end
function D.res(name, ok, info)
  lab.note(("DEMO %s %s %s"):format(name, ok and "WORKS" or "FAILED", info or ""))
end
return D
