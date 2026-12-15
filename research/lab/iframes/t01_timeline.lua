return function(lab)
  local C = lab.include("common"); C.init(lab)

  -- A: lab.kill(1) timeline of inv / frz / global freeze
  lab.reset()
  lab.section("A kill1 timeline")
  lab.kill(1)
  local last = ""
  lab.run(170, nil, nil, { log = false, each = function(t)
    local s = ("G%d | p1 %s | p0 %s"):format(C.freeze(), C.snap(1), C.snap(0))
    local key = ("G%d inv%d frz%d st%d"):format(C.freeze(), C.inv(1), C.frz(1), lab.p(1).state)
    if key ~= last then lab.note(("t%d %s"):format(t, s)); last = key end
  end })

  -- B: stab gap sweep, victim unarmed standing, attacker armed; record timings
  lab.section("B stab gap sweep")
  for gap = 8, 56, 4 do
    C.duel(gap, true, false)
    local r = C.trial(60, { { 1, 1, "attack" } }, nil)
    lab.note(("gap %d: %s"):format(gap, C.out(r)))
  end
  -- B2: same but victim armed (default guard)
  for gap = 8, 56, 4 do
    C.duel(gap, true, true)
    local r = C.trial(60, { { 1, 1, "attack" } }, nil)
    lab.note(("armedvictim gap %d: %s"):format(gap, C.out(r)))
  end

  -- C: detailed timeline of one stab kill (gap 24 unarmed victim)
  C.duel(20, true, false)
  lab.section("C stab kill detail")
  last = ""
  lab.run(40, { { 1, 1, "attack" } }, nil, { log = true, events = true, each = function(t)
    lab.note(("t%d G%d p0[%s 80=%08x 84=%08x] p1[%s 84=%08x 70=%08x]"):format(t, C.freeze(), C.snap(0),
      lab.peek(0, 0x80, "u32"), lab.peek(0, 0x84, "u32"), C.snap(1), lab.peek(1, 0x84, "u32"), lab.peek(1, 0x70, "u32")))
  end })

  -- D: room entry. kill p1, p0 runs right into next room.
  lab.reset()
  lab.section("D room entry")
  lab.kill(1)
  last = ""
  lab.run(400, function(t) return (t % 20 < 10) and "right+jump" or "right" end, nil, { log = false, events = true, each = function(t)
    local key = ("G%d inv%d frz%d st%d rm%d"):format(C.freeze(), C.inv(1), C.frz(1), lab.p(1).state, lab.active_room())
    if key ~= last then lab.note(("t%d %s | p1 %s | p0 %s"):format(t, key, C.snap(1), C.snap(0))); last = key end
  end })
end
