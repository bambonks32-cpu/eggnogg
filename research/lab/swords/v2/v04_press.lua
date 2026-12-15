local C
local H = { none = "", up = "up", down = "down" }
local HN = { "none", "up", "down" }
return function(lab)
  C = lab.include("common"); C.setup(lab)
  lab.section("A bind range: both hold guards g0/g1 (settled 20), ev bit 0x10 (bound) after 3 ticks; cells = gap list bound")
  for _, g0 in ipairs(HN) do for _, g1 in ipairs(HN) do
    local b = {}
    for gap = 8, 40 do
      C.duel(gap, { pre0 = H[g0], pre1 = H[g1] })
      lab.run(3, H[g0], H[g1], { log=false })
      if bit.band(C.ev(0), 0x1000) ~= 0 then b[#b+1] = gap end
    end
    lab.note(("p0 %s p1 %s: bound(0x1000) at gaps %s"):format(g0, g1, table.concat(b, ",")))
  end end
  lab.section("B attacker p0 at tick a, both guards held from settle (old). rows g0, cols g1, gap 20; also gaps 14 and 26")
  for _, gap in ipairs({ 14, 20, 26 }) do
    lab.table("old guards, p0 attacks at t3, gap " .. gap, HN, HN, function(g0, g1)
      C.duel(gap, { pre0 = H[g0], pre1 = H[g1] })
      local r = C.go(70, C.taps(H[g0], {3}), H[g1])
      return C.oc(r) .. (r.fs0 and ("/U0@" .. r.fs0 .. "x" .. r.stun0) or "") .. (r.fs1 and ("/U1@" .. r.fs1 .. "x" .. r.stun1) or "")
    end, { corner = "g0\\g1" })
  end
  lab.section("C fresh press: p0 neutral settled, holds H0 from tick 1, attacks at tick a; p1 holds H1 (old). gap 20")
  for _, h1 in ipairs(HN) do
    lab.table("p1 old guard " .. h1 .. ": rows p0 hold, cols attack tick", { "none", "up", "down" }, lab.range(1, 16, 1), function(h0, a)
      C.duel(20, { pre1 = H[h1] })
      local r = C.go(70, C.taps(H[h0], {a}), H[h1])
      return C.oc(r)
    end, { corner = "h0\\a" })
  end
  lab.section("D reversal: p1 holds UP from tick 1 (fresh). p0 holds H0 from tick r, attacks at r+d. gap 20")
  for _, h0 in ipairs({ "up", "down", "none" }) do
    lab.table("p0 holds " .. h0 .. ": rows r, cols d", { 1, 2, 3, 5, 8, 12, 20 }, lab.range(0, 14, 1), function(r, d)
      C.duel(20)
      local in0 = function(t) local s = (t >= r) and H[h0] or ""; if t == r + d then s = s .. "+attack" end; return s end
      local rr = C.go(80, in0, "up")
      return C.oc(rr)
    end, { corner = "r\\d" })
  end
  lab.section("D2 reversal with p1 DOWN")
  for _, h0 in ipairs({ "up", "down" }) do
    lab.table("p0 holds " .. h0 .. " (p1 down from 1)", { 1, 3, 5, 8, 12 }, lab.range(0, 14, 1), function(r, d)
      C.duel(20)
      local in0 = function(t) local s = (t >= r) and H[h0] or ""; if t == r + d then s = s .. "+attack" end; return s end
      return C.oc(C.go(80, in0, "down"))
    end, { corner = "r\\d" })
  end
  lab.section("E press-attack trace: p0 holds up from 1, attacks at 3, gap 20 (fresh) -> disarm?")
  C.duel(20)
  C.go(45, C.taps("up", {3}), nil, { trace = true })
  lab.section("E2 press-attack trace old guard: p0 up pre-held, attacks at 3")
  C.duel(20, { pre0 = "up" })
  C.go(45, C.taps("up", {3}), nil, { trace = true })
end
