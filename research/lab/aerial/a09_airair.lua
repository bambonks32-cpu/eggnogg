-- a09: air against air. p0 (left) and p1 (right) both jump toward each other; p1 jumps d ticks after p0.
-- Each may attack k ticks after its own jump (or not). rows = gap, cols = d.
return function(lab)
  local C = lab.include("common"); C.setup(lab)
  local A = lab.include("common2"); A.setup(lab, C)
  local GAPS = lab.range(30, 120, 10)
  local DS = lab.range(-20, 20, 4)
  local CASES = {
    { "armed both, no attack", true, true, nil, nil },
    { "armed both, both air fleche k8", true, true, 8, 8 },
    { "armed both, p0 fleche k8, p1 none", true, true, 8, nil },
    { "armed both, p0 fleche k14, p1 fleche k8", true, true, 14, 8 },
    { "unarmed both, both kick k8", false, false, 8, 8 },
    { "unarmed both, p0 kick k14, p1 kick k8", false, false, 14, 8 },
    { "unarmed both, no attack", false, false, nil, nil },
    { "p0 unarmed kick k8 vs p1 armed none", false, true, 8, nil },
    { "p0 unarmed kick k8 vs p1 armed fleche k8", false, true, 8, 8 },
    { "p0 unarmed kick k14 vs p1 armed fleche k8", false, true, 14, 8 },
  }
  for _, cs in ipairs(CASES) do
    lab.table(cs[1] .. " (rows gap, cols d = p1 jump delay)", GAPS, DS, function(gap, d)
      lab.reset()
      lab.place(0, { x = 760 - gap / 2, facing = 1, sword = cs[2] })
      lab.place(1, { x = 760 + gap / 2, facing = -1, sword = cs[3] })
      lab.run(30, nil, nil, { log = false })
      local J0 = 21; local J1 = 21 + d
      local l0, l1
      local function mk(i, J, k, dir)
        return function(t)
          local p = lab.p(i)
          local landed = (i == 0) and l0 or l1
          if t > J + 1 and p.grounded and not landed then if i == 0 then l0 = t else l1 = t end end
          landed = (i == 0) and l0 or l1
          local s = (t >= J and not landed) and dir or ""
          if t == J then s = s .. "+jump" end
          if k and t == J + k then s = s .. "+attack" end
          return s
        end
      end
      local c = A.trial(110, mk(0, J0, cs[4], "right"), mk(1, J1, cs[5], "left"), { stop = function(t) return l0 and l1 and t > math.max(l0, l1) + 10 end })
      return c
    end, { corner = "gap" })
  end
end
