-- races and interference
return function(lab)
  local C = lab.include("common")
  local F = C.F
  C.reset(lab)
  local S0 = lab.save()
  local function setup(x0, x1, a0, a1, f0, f1)
    lab.load(S0)
    lab.place(0, { x = x0, sword = a0 or false, facing = f0 or (x0 < x1 and 1 or -1) })
    lab.place(1, { x = x1, sword = a1 or false, facing = f1 or (x1 < x0 and 1 or -1) })
    C.q(lab, 12)
  end
  -- 1. same tick duck race
  lab.section("same tick races")
  for _, cfg in ipairs({ { 780, 800, 790 }, { 800, 780, 790 }, { 785, 795, 790 }, { 795, 785, 790 } }) do
    setup(cfg[1], cfg[2])
    C.lying(lab, cfg[3])
    local who
    lab.run(5, { { 1, 5, "down" }, { 1, 1, "jump" } }, { { 1, 5, "down" }, { 1, 1, "jump" } }, { log = false })
    lab.note(F("duck race P0 at %d P1 at %d sword %d: P0 armed %s P1 armed %s", cfg[1], cfg[2], cfg[3], tostring(lab.p(0).sword), tostring(lab.p(1).sword)))
  end
  -- floating sword between two jumpers (air catch race)
  for _, cfg in ipairs({ { 786, 794, 790 }, { 794, 786, 790 } }) do
    setup(cfg[1], cfg[2])
    local a
    lab.run(40, { { 1, 1, "jump" } }, { { 1, 1, "jump" } }, { log = false, each = function(t, lab)
      if t == 15 then local p = lab.p(0); a = C.float(lab, cfg[3], p.y + p.vy + 4) end
    end, stop = function() return lab.p(0).sword or lab.p(1).sword end })
    lab.note(F("air race P0 at %d P1 at %d: P0 armed %s P1 armed %s", cfg[1], cfg[2], tostring(lab.p(0).sword), tostring(lab.p(1).sword)))
  end
  -- slide race from equal distances
  for _, cfg in ipairs({ { 690, 890 }, { 890, 690 } }) do
    setup(cfg[1], cfg[2])
    C.lying(lab, 790)
    local t0, t1
    local d0 = cfg[1] < 790 and "right" or "left"
    local d1 = cfg[2] < 790 and "right" or "left"
    lab.run(120, { { 1, 120, d0 }, { 20, 120, "down" }, { 20, 20, "jump" } }, { { 1, 120, d1 }, { 20, 120, "down" }, { 20, 20, "jump" } }, { log = false, each = function(t, lab)
      if lab.p(0).sword and not t0 then t0 = t end
      if lab.p(1).sword and not t1 then t1 = t end
    end })
    lab.note(F("slide race P0 from %d P1 from %d: P0 armed at %s P1 armed at %s, P0 x %.1f P1 x %.1f", cfg[1], cfg[2], tostring(t0), tostring(t1), lab.p(0).x, lab.p(1).x))
  end

  -- 2. stab vs the picker: armed P0 at distance d stabs at tick s; unarmed P1 ducks (pickup) at tick 10
  lab.section("stab the picker")
  local cols = {}
  for s = 1, 30, 1 do cols[#cols + 1] = s end
  for _, d in ipairs({ 20, 26, 32, 40, 50 }) do
    local line = {}
    for _, s in ipairs(cols) do
      setup(760, 760 + d, true, false)
      C.lying(lab, 760 + d + 6)
      local res = "."
      lab.run(60, { { s, s, "attack" } }, { { 10, 40, "down" }, { 10, 10, "jump" } }, { log = false, stop = function(t, lab)
        if lab.p(1).dead then res = lab.p(1).sword and "K" or "k"; return true end
        if lab.p(0).dead then res = "X"; return true end
      end })
      if res == "." and lab.p(1).sword then res = "a" end
      line[#line + 1] = res
    end
    lab.note(F("d=%d stab tick 1..30 (P1 ducks for sword at tick 10): %s  [K=P1 killed after re-arming, k=killed unarmed, a=P1 armed alive, X=P0 died]", d, table.concat(line)))
  end
  -- 3. P1 ducks-picks then P0 (armed) stabs: can the freshly armed ducking P1 block? P1 holds up/none/down guard after release?
  lab.section("ducking armed P1 vs stab")
  for _, d in ipairs({ 24, 30, 36 }) do
    local line = {}
    for s = 1, 25 do
      setup(760, 760 + d, true, false)
      C.lying(lab, 760 + d + 6)
      local res = "."
      lab.run(70, { { s, s, "attack" } }, { { 1, 40, "down" }, { 1, 1, "jump" } }, { log = false, stop = function(t, lab)
        if lab.p(1).dead then res = "K"; return true end
        if lab.p(0).dead then res = "X"; return true end
      end })
      line[#line + 1] = res
    end
    lab.note(F("d=%d P1 duck-picks at tick 1 and keeps down; P0 stabs at tick 1..25: %s", d, table.concat(line)))
  end

  -- 4. can players or attacks move a lying sword?
  lab.section("moving swords")
  local function moved(label, spec0, sx)
    setup(700, 1000, false, true)
    local a = C.lying(lab, sx)
    lab.place(0, { x = 700, sword = true })
    C.q(lab, 2)
    lab.run(120, spec0, nil, { log = false })
    local s = C.sread(lab, a)
    lab.note(F("%s: sword %s, x %.2f -> %.2f", label, s.active ~= 0 and "present" or "gone", sx, s.x))
  end
  moved("armed run through", { { 1, 120, "right" } }, 760)
  moved("armed run + slide through (armed slide)", { { 1, 120, "right" }, { 15, 120, "down" }, { 15, 15, "jump" } }, 760)
  moved("armed stab at sword", { { 1, 20, "right" }, { 22, 22, "attack" } }, 760)
  moved("armed throw hits lying sword", { { 1, 30, "right" }, { 2, 20, "attack" } }, 790)
  -- unarmed kick and punch next to a lying sword (unarmed so pick-up does not interfere: but ducking picks... kicks do not)
  setup(700, 1000, false, true)
  local a = C.lying(lab, 730)
  lab.run(60, { { 1, 6, "right" }, { 6, 6, "attack" } }, nil, { log = false })
  lab.note(F("unarmed run-kick over lying sword: sword x 730 -> %.2f active %d p0 armed %s", lab.peek(a, 0x24, "f32"), lab.peek(a, 0, "u8"), tostring(lab.p(0).sword)))
  -- thrown sword hits a lying sword: positions after
  setup(600, 1000, true, true)
  local b = C.lying(lab, 700)
  local seen = {}
  lab.run(100, { { 1, 17, "right" }, { 2, 25, "attack" } }, nil, { log = false })
  local l = {}
  for _, s in ipairs(C.swords(lab)) do local r = C.sread(lab, s.ptr); l[#l + 1] = F("(%.1f,%.1f v%.2f)", r.x, r.y, r.vx) end
  lab.note("thrown sword through a lying sword at 700: swords now " .. table.concat(l, " "))
end
