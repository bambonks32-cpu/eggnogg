-- t2: throw vs stab input rules (map open, floor y=160)
local function seqwatch(lab)
  local w = { s = {}, last = nil }
  w.each = function(t, lab)
    local p = lab.p(0)
    local k = p.state
    if k ~= w.last then w.s[#w.s + 1] = F("%d@%d", k, t); w.last = k end
  end
  w.str = function() return table.concat(w.s, " ") end
  return w
end
local function setup(lab)
  lab.reset()
  lab.place(0, { x = 600, facing = 1, sword = true })
  lab.place(1, { x = 560, facing = 1, sword = true })
  lab.run(10, nil, nil, { log = false, each = function() god(lab, 1) end })
end
local function exp(lab, label, n, in0)
  local tr, w = tracker(lab), seqwatch(lab)
  lab.run(n, in0, nil, { log = false, each = chain(tr.each, w.each, function() god(lab, 1) end) })
  lab.note(F("%s | states %s | %s", label, w.str(), tr.ptr and tr.summary() or "NO THROW"))
end

return function(lab)
  setup(lab)
  lab.note(F("facing check p0 f=%d x=%.1f", lab.p(0).facing, lab.p(0).x))
  -- A1: ground, run 20 then attack held L
  for L = 1, 18 do
    setup(lab)
    exp(lab, F("A1 ground run20 hold=%d", L), 70, { {1, 70, "right"}, {21, 20 + L, "attack"} })
  end
  -- A2: air, jump then attack at tick 6 held L
  for L = 1, 18 do
    setup(lab)
    exp(lab, F("A2 air standjump hold=%d", L), 70, { {1, 1, "jump"}, {6, 5 + L, "attack"} })
  end
  -- A3: from stance, direction pressed k ticks before attack (k=0 same tick), attack held 20
  for k = 0, 6 do
    setup(lab)
    exp(lab, F("A3 stance dir-lead=%d", k), 60, { {10 - k, 60, "right"}, {10, 30, "attack"} })
  end
  -- A3b: stance, attack held 20, no direction
  setup(lab)
  exp(lab, "A3b stance attack hold 20", 60, { {10, 30, "attack"} })
  -- A3c: stance, left (away) + attack
  for k = 0, 3 do
    setup(lab)
    exp(lab, F("A3c stance LEFT lead=%d", k), 60, { {10 - k, 60, "left"}, {10, 30, "attack"} })
  end
  -- A4: run 20, release direction, attack k ticks later (held 20)
  for k = 0, 8 do
    setup(lab)
    exp(lab, F("A4 run20 release dir, attack after %d", k), 70, { {1, 20, "right"}, {21 + k, 41 + k, "attack"} })
  end
  -- A5: attack pressed while airborne k ticks before landing of a standjump (jump lasts ~35 ticks), held 20
  for k = 26, 40, 2 do
    setup(lab)
    exp(lab, F("A5 standjump attack at %d", k), 80, { {1, 1, "jump"}, {k, k + 20, "attack"} })
  end
  -- A6: tap attack while running then hold direction: buffer use (press during run at tick 21 one tick)
  for L = 1, 6 do
    setup(lab)
    exp(lab, F("A6 run20 tap+rehold gap: tap 1 tick, re-hold after %d", L), 70, { {1, 70, "right"}, {21, 21, "attack"}, {21 + L, 45, "attack"} })
  end
  -- A7: backward: facing right, opponent ahead; hold left (run away) and throw
  setup(lab)
  lab.place(1, { x = 900, facing = -1, sword = true })
  lab.run(5, nil, nil, { log = false })
  exp(lab, "A7 run LEFT (away from opp at right) 20 then hold attack", 70, { {1, 70, "left"}, {21, 40, "attack"} })
  setup(lab)
  lab.place(1, { x = 900, facing = -1, sword = true })
  lab.run(5, nil, nil, { log = false })
  exp(lab, "A7b run LEFT 20, at attack switch to right", 70, { {1, 20, "left"}, {21, 70, "right"}, {21, 40, "attack"} })
  setup(lab)
  lab.place(1, { x = 900, facing = -1, sword = true })
  lab.run(5, nil, nil, { log = false })
  exp(lab, "A7c jump back-left then attack holding right", 70, { {1, 6, "left"}, {1, 1, "jump"}, {7, 70, "right"}, {7, 27, "attack"} })
end
