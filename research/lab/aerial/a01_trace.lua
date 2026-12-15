-- a01: per-tick traces of air attacks (armed and unarmed), opponent far away
return function(lab)
  local C = lab.include("common"); C.setup(lab)
  local function tr(t)
    local p = lab.p(0)
    local tx, ty = C.tip(0); local hx, hy = C.hand(0)
    lab.note(("t%02d %-6s sp%2d x=%.2f y=%.2f vx=%.3f vy=%.3f fl=%x c89=%d b91=%d g=%.1f tip=(%.1f,%.1f) hand=(%.1f,%.1f) sw=%d co=%x")
      :format(t, C.st(0), p.sprite, p.x, p.y, p.vx, p.vy, C.flags(0), C.cnt(0), C.b(0, 0x91), C.guard(0), tx, ty, hx, hy,
        C.armed(0) and 1 or 0, C.b(0, 0xad)))
  end
  local cases = {
    { "armed tap atk t8 neutral", true, { {1,1,"jump"}, {8,8,"attack"} } },
    { "armed hold atk t8..40 neutral", true, { {1,1,"jump"}, {8,40,"attack"} } },
    { "armed tap atk t8 down held", true, { {1,1,"jump"}, {8,8,"attack"}, {2,60,"down"} } },
    { "armed tap atk t8 up held", true, { {1,1,"jump"}, {8,8,"attack"}, {2,60,"up"} } },
    { "armed tap atk t8 forward held", true, { {1,1,"jump"}, {8,8,"attack"}, {2,60,"right"} } },
    { "unarmed tap atk t8 neutral", false, { {1,1,"jump"}, {8,8,"attack"} } },
    { "unarmed tap atk t20 neutral", false, { {1,1,"jump"}, {20,20,"attack"} } },
    { "unarmed tap atk t8 forward", false, { {1,1,"jump"}, {8,8,"attack"}, {1,60,"right"} } },
    { "unarmed tap atk t30 (late) forward", false, { {1,1,"jump"}, {30,30,"attack"}, {1,60,"right"} } },
  }
  for _, c in ipairs(cases) do
    lab.reset()
    lab.place(0, { x = 700, facing = 1, sword = c[2] })
    lab.place(1, { x = 1000, facing = -1, sword = true })
    lab.run(20, nil, nil, { log = false })
    lab.section(c[1])
    lab.note("== " .. c[1])
    lab.run(70, c[3], nil, { log = false, each = function(t) tr(t) end })
  end
end
