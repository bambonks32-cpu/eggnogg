-- a06: traces of selected jump-in cells (both players per tick around the interaction)
return function(lab)
  local C = lab.include("common"); C.setup(lab)
  local A = lab.include("common2"); A.setup(lab, C)
  local function d(i)
    local p = lab.p(i); local tx, ty = C.tip(i); local hx, hy = C.hand(i)
    return ("%s sp%d x=%.1f y=%.1f vx=%.2f vy=%.2f tip=(%.1f,%.1f) hand=(%.1f,%.1f) fl=%x ev=%x hp=%d sw=%d"):format(C.sh(i), p.sprite, p.x, p.y, p.vx, p.vy, tx, ty, hx, hy, C.flags(i), C.ev(i), C.hp(i), C.armed(i) and 1 or 0)
  end
  local cases = {
    { "armed noatk gap50 vs mid", true, "mid", 50, nil },
    { "armed noatk gap62 vs mid", true, "mid", 62, nil },
    { "armed noatk gap50 vs hi", true, "hi", 50, nil },
    { "armed k19 gap50 vs mid (air fleche kill)", true, "mid", 50, 19 },
    { "armed k11 gap32 vs mid (X)", true, "mid", 32, 11 },
    { "unarmed k7 gap38 vs mid (X)", false, "mid", 38, 7 },
    { "unarmed k15 gap44 vs mid (2)", false, "mid", 44, 15 },
    { "unarmed k29 gap62 vs una (b)", false, "una", 62, 29 },
    { "unarmed k3 gap14 vs una (S)", false, "una", 14, 3 },
  }
  for _, c in ipairs(cases) do
    lab.reset()
    local pre1, in1 = A.def(c[3])
    lab.place(0, { x = 700, facing = 1, sword = c[2] })
    lab.place(1, { x = 700 + c[4], facing = -1, sword = c[3] ~= "una" })
    lab.run(30, nil, pre1, { log = false })
    lab.section(c[1]); lab.note("== " .. c[1])
    local landed
    lab.run(55, function(t)
      local s = (t <= 2 or not lab.p(0).grounded) and not landed and "right" or ""
      if t > 2 and lab.p(0).grounded then landed = landed or t end
      if t == 1 then s = s .. "+jump" end
      if c[5] and t == 1 + c[5] then s = s .. "+attack" end
      return s
    end, in1, { log = false, each = function(t)
      if t >= 8 then lab.note(("t%02d | %s || %s"):format(t, d(0), d(1))) end
    end, stop = function(t) return C.dead(0) or C.dead(1) end })
    lab.note(("end: p0 %s p1 %s"):format(d(0), d(1)))
  end
end
