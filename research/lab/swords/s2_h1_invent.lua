-- Block H: inventions (each section one idea)
local C
local ffi = require("ffi")
local set_tile_fn = ffi.cast("void (__cdecl *)(int, int, int)", 0x434B00)
local function box(c1, r1, c2, r2, id) for c = c1, c2 do for r = r1, r2 do set_tile_fn(33 + c, r, id) end end end
local EMPTY, SOLID = 0x14, 1
local function ranges(list)
  local out, i = {}, 1
  while i <= #list do local j = i; while j < #list and list[j + 1] == list[j] + 1 do j = j + 1 end
    out[#out + 1] = (i == j) and tostring(list[i]) or (list[i] .. "-" .. list[j]); i = j + 1 end
  return #out > 0 and table.concat(out, ",") or "none"
end
return function(lab)
  C = lab.include("s2_common"); C.setup(lab)
  -- H1 stab lunge off a ledge: does leaving the ground or landing end the stab early? p0 stands e px from a 1-tile drop
  lab.section("H1 stab off a 1-tile drop: p0 at e px from the edge stabs; when can it act again (jump probe), vs flat")
  for _, e in ipairs({ 0, 4, 8, 12, 16, 24, 999 }) do
    lab.reset()
    if e ~= 999 then box(17, 9, 32, 9, EMPTY) end           -- drop of one tile starting at x 800
    local x = (e == 999) and 760 or (800 - e - 1)
    lab.place(0, { x = x, facing = 1, sword = true }); lab.place(1, { x = 1000, facing = -1, sword = true })
    lab.run(20, nil, nil, { log = false })
    local a = C.first_act(0, 60, nil, "jump", "jump", C.sched({ { 1, 1, "attack" } }), 2)
    local seq, last = {}, nil
    lab.run(40, C.sched({ { 1, 1, "attack" } }), nil, { log = false, each = function(t) local s = C.sh(0) .. (lab.p(0).grounded and "g" or "a"); if s ~= last then last = s; seq[#seq + 1] = t .. s end end })
    lab.note(("H1 edge %s: first jump t%s; states %s"):format(e == 999 and "flat" or (e .. "px"), tostring(a), table.concat(seq, ",")))
  end
  -- H2 bind push off a ledge: mid vs mid bind at gap 20, pit behind p1 at distance e; p0 holds forward (no attack)
  lab.section("H2 bind push: p0 holds toward in a mid-mid bind, pit e px behind p1; p1 holds nothing / pushes back / steps back")
  for _, e in ipairs({ 4, 12, 20, 32, 48 }) do
    local row = {}
    for _, d in ipairs({ "none", "push", "back" }) do
      lab.reset()
      local R = 800; box(math.floor((R + e - 528) / 16) + 1, 9, 32, 11, EMPTY)
      lab.place(0, { x = R - 20, facing = 1, sword = true }); lab.place(1, { x = R, facing = -1, sword = true })
      lab.run(20, nil, nil, { log = false })
      local in1 = (d == "push") and "left" or ((d == "back") and "right" or nil)
      local fell
      local r = C.trial(240, "right", in1, { each = function(t) if not fell and lab.p(1).y > 150 then fell = t end end })
      row[#row + 1] = ("%s=%s%s"):format(d, C.oc(r), fell and ("f" .. fell) or "")
    end
    lab.note(("H2 pit %d px behind p1: %s"):format(e, table.concat(row, " ")))
  end
  -- H3 chained-stab height switch (frame trap?): p0 mid stab t1 (blocked by mid), holds h2 from tick 17, chain press t20 -> stab 2 on t24
  lab.section("H3 chain mixup: p0 stab t1 mid (blocked), switch to h2 from t17, re-press t20 (stab 2 at t24); p1 behaviours")
  local B = { mid = function() return nil end, copyH = function() return C.sched({ { 18, 99, "up" } }) end,
    stab20 = function() return C.sched({ { 20, 20, "attack" } }) end, stabL20 = function() return C.sched({ { 16, 99, "down" }, { 20, 20, "attack" } }) end,
    jumpB = function() return C.sched({ { 2, 99, "right" }, { 4, 4, "jump" } }) end, back = function() return "right" end }
  for _, gap in ipairs({ 20, 26, 30, 36 }) do
    for _, h2 in ipairs({ "up", "down" }) do
      local row = {}
      for _, bn in ipairs({ "mid", "copyH", "stab20", "stabL20", "jumpB", "back" }) do
        C.duel2(gap)
        local r = C.trial(90, C.sched({ { 1, 1, "attack" }, { 17, 99, h2 }, { 20, 20, "attack" } }), B[bn]())
        row[#row + 1] = bn .. "=" .. C.oc(r)
      end
      lab.note(("H3 gap %d chain to %s: %s"):format(gap, h2, table.concat(row, " ")))
    end
  end
  -- H4 baiting a reversal: p0 taps up for b ticks in a mid bind then returns to mid; p1 reacts with down+attack d ticks after p0's press
  lab.section("H4 press bait: p0 holds up t1..b then mid; p1 holds down from 1+d and attacks at 3+d (a reversal attempt)")
  for _, b in ipairs({ 1, 2, 3, 4, 6 }) do
    local row = {}
    for d = 0, 8 do
      C.duel2(20)
      local r = C.trial(70, C.sched({ { 1, b, "up" } }), C.sched({ { 1 + d, 99, "down" }, { 3 + d, 3 + d, "attack" } }))
      row[#row + 1] = ("d%d=%s"):format(d, C.oc(r))
    end
    lab.note(("H4 bait up %d ticks: %s"):format(b, table.concat(row, " ")))
  end
  -- H5 run-away turn stab (kara-like): p0 runs AWAY for w ticks then presses toward+attack; reach vs a high-guard p1
  lab.section("H5 turn stab out of a run away: p0 runs left w ticks (from gap g), then right+attack on one tick; kill?")
  for _, w in ipairs({ 6, 12, 20 }) do
    local row = {}
    for g = 20, 70, 5 do
      C.duel2(g, { pre1 = "up" })
      local l = { { 1, 1, "down+jump" }, { 1, w, "left" }, { w + 1, w + 1, "right+attack" } }
      local gp
      local r = C.trial(70, C.sched(l), "up", { each = function(t) if t == w + 1 then gp = C.gapnow() end end })
      row[#row + 1] = ("g%d(%.0f)=%s"):format(g, gp or -1, C.oc(r))
    end
    lab.note(("H5 run away %d ticks then turn-stab: %s"):format(w, table.concat(row, " ")))
  end
  -- H6 buffers out of stun: p1 offbalanced by a press (t12 attack, gap 20); p1 holds attack / down+jump / jump during the stun
  lab.section("H6 inputs held or pressed during a 30-tick stun (p1 offbalanced at t13): what comes out on exit")
  for _, act in ipairs({ "hold attack", "press attack late", "hold toward+attack", "press down+jump late", "hold down+jump", "press jump late", "hold up" }) do
    C.duel2(20)
    local in1
    if act == "hold attack" then in1 = C.sched({ { 14, 99, "attack" } }) end
    if act == "press attack late" then in1 = C.sched({ { 40, 40, "attack" } }) end
    if act == "hold toward+attack" then in1 = C.sched({ { 14, 99, "left+attack" } }) end
    if act == "press down+jump late" then in1 = C.sched({ { 40, 99, "down" }, { 40, 40, "jump" } }) end
    if act == "hold down+jump" then in1 = C.sched({ { 14, 99, "down+jump" } }) end
    if act == "press jump late" then in1 = C.sched({ { 40, 40, "jump" } }) end
    if act == "hold up" then in1 = C.sched({ { 14, 99, "up" } }) end
    local seq, last = {}, nil
    lab.run(70, C.sched({ { 1, 99, "up" }, { 12, 12, "attack" } }), in1, { log = false, each = function(t) local s = C.sh(1); if s ~= last then last = s; seq[#seq + 1] = t .. s end end })
    lab.note(("H6 %s: p1 states %s"):format(act, table.concat(seq, ",")))
  end
  -- H7 same-tick symmetric actions with swapped player slots (asymmetry hunt)
  lab.section("H7 same-tick mirrored actions: outcome with p0 left / p1 right, then sides swapped")
  local acts = {
    { "fleche vs fleche g120", 120, function(fw) return C.sched({ { 1, 99, fw }, { 20, 20, "attack" } }) end },
    { "high fleche vs low fleche g120", 120, function(fw, i) return C.sched({ { 1, 99, fw .. (i == 0 and "+up" or "+down") }, { 20, 20, "attack" } }) end },
    { "jump-in vs jump-in g60", 60, function(fw) return C.sched({ { 1, 99, fw }, { 1, 1, "jump" }, { 8, 8, "attack" } }) end },
    { "glide vs glide g120", 120, function(fw) return C.sched({ { 1, 19, fw }, { 20, 20, "attack" } }) end },
    { "M vs H stab g43", 43, function(fw, i) return C.sched({ { 1, 99, i == 0 and "" or "up" }, { 6, 6, "attack" } }) end },
    { "walk-in H vs L g40", 40, function(fw, i) return C.sched({ { 1, 99, fw .. (i == 0 and "+up" or "+down") } }) end },
  }
  for _, a in ipairs(acts) do
    C.duel2(a[2])
    local r = C.trial(150, a[3]("right", 0), a[3]("left", 1))
    lab.reset(); lab.place(1, { x = 792 - math.floor(a[2] / 2), facing = 1, sword = true }); lab.place(0, { x = 792 - math.floor(a[2] / 2) + a[2], facing = -1, sword = true })
    lab.run(20, nil, nil, { log = false })
    local r2 = C.trial(150, a[3]("left", 0), a[3]("right", 1))
    lab.note(("H7 %s: p0 left -> %s | p0 right -> %s"):format(a[1], C.oc(r), C.oc(r2)))
  end
  -- H8 re-arm and stab in one motion: p0 unarmed, a sword lies 30 px in front, p1 armed mid guard further on
  lab.section("H8 slide pickup into an instant stab: p0 unarmed runs, slide-picks a sword lying between, attack buffered on slide ticks 7-15")
  for _, sx in ipairs({ 40, 60 }) do
    local row = {}
    for a = 4, 24, 2 do
      lab.reset()
      lab.place(0, { x = 700, facing = 1, sword = false }); lab.place(1, { x = 700 + sx + 40, facing = -1, sword = true })
      lab.run(10, nil, "up", { log = false })
      lab.spawn_sword(700 + sx, 140, 0, 0)
      lab.run(10, nil, "up", { log = false })
      local r = C.trial(120, C.sched({ { 1, 99, "right" }, { 8, 99, "down" }, { 8, 8, "jump" }, { 8 + a, 8 + a, "attack" } }), "up")
      row[#row + 1] = ("a%d=%s%s"):format(a, C.oc(r), C.armed(0) and "+arm" or "")
    end
    lab.note(("H8 sword %d px ahead, p1 40 px beyond (high guard): %s"):format(sx, table.concat(row, " ")))
  end
  -- H9 posthumous stab: p0 stabs, p1's thrown sword hits p0 during the lunge. Does p0's stab still kill?
  lab.section("H9 trade with a thrown sword: p1 throws flat from 100 at t2; p0 runs in and stabs at t s")
  local row = {}
  for s = 10, 40, 2 do
    C.duel2(100)
    local r = C.trial(120, C.sched({ { 1, s - 1, "right" }, { s, s, "attack" } }), C.sched({ { 1, 99, "left" }, { 2, 18, "attack" } }))
    row[#row + 1] = ("s%d=%s"):format(s, C.oc(r))
  end
  lab.note("H9 " .. table.concat(row, " "))
  -- H10 stab during the opponent's landing (jump-in punished on landing): p1 jumps in (mid, no attack) from 50; p0 stabs at n
  lab.section("H10 empty jump-in from 50 (no attack): p0 stab height h at n; which n kill the jumper")
  for _, h in ipairs({ "", "up", "down" }) do
    local k = {}
    for n = 1, 40 do
      C.duel2(50, { pre0 = h })
      local r = C.trial(80, C.sched({ { 1, 99, h }, { n, n, "attack" } }), C.sched({ { 1, 99, "left" }, { 1, 1, "jump" } }))
      if r.d1 and not r.d0 then k[#k + 1] = n end
    end
    lab.note(("H10 stab %s kills the empty jumper for n = %s"):format(h == "" and "M" or h, ranges(k)))
  end
  -- H11 stab into a corpse slide / body: after killing p1, does the corpse block or carry anything? (corpse vs next fight skipped)
  -- H12 double fleche: fleche, land, immediately a second fleche (run kept): time between the two stabs
  lab.section("H12 fleche chain: run, tap at t10, re-tap attack at t10+r; when does the 2nd fleche start")
  for r0 = 20, 40, 2 do
    C.duel2(300, { x0 = 560 })
    local starts, last = {}, nil
    lab.run(90, C.sched({ { 1, 99, "right" }, { 10, 10, "attack" }, { 10 + r0, 10 + r0, "attack" } }), nil, { log = false, each = function(t) local s = C.sh(0); if s ~= last then last = s; starts[#starts + 1] = t .. s end end })
    lab.note(("H12 re-tap +%d: %s"):format(r0, table.concat(starts, ",")))
  end
end
