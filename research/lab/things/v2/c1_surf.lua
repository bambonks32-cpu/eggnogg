-- c1: what a flying sword does at each surface (map surf). Spawned lethal swords (0x89 = 0).
-- Map surf (center room x 528..1056): left wall col0, right wall col32 (x>=1040); ceiling y<32 for x<720;
-- hanging spike x592..608 y32..48; floating block x912..928 y80..96; solid platform x656..704 y96..112;
-- pillar x848..864 y96..144; one-way '!' platform x944..992 y96..112; spikes x560..592 floor; mine x608..624 floor;
-- water x992..1024 floor; floor top y=144.
local T, F
local function setup(lab)
  lab.reset()
  lab.place(0, { x = 770, facing = -1, sword = true })
  lab.place(1, { x = 800, facing = 1, sword = true })
  T.clear_swords(lab)
  lab.run(5, nil, nil, { log = false })
end

-- fire a sword and describe its life: contact events, lethal end, rest, gone, mines, deaths
local function fire(lab, x, y, vx, vy, n, o)
  o = o or {}
  if not o.keep then setup(lab) end
  if o.pre then o.pre(lab) end
  local ptr = lab.spawn_sword(x, y, vx, vy, 0)
  lab.poke(ptr, 0x89, "u8", o.cd or 0)
  local ev, last = {}, T.sread(lab, ptr)
  local r = { ev = ev, ptr = ptr }
  local mines0 = 0
  lab.run(n or 240, o.in0, o.in1, { log = false, each = function(t, lab)
    local s = T.sread(lab, ptr)
    if s.active == 0 or s.ty ~= 2 then
      if not r.gone then r.gone = t; r.gonepos = F("%.0f,%.0f", last.x, last.y) end
      return
    end
    local exvx, exvy = last.vx, last.vy + 0.075
    if math.abs(s.vx - exvx) > 0.002 or math.abs(s.vy - exvy) > 0.002 then
      if #ev < 12 then
        ev[#ev + 1] = F("t%d@%.0f,%.0f %.2f,%.2f>%.2f,%.2f", t, s.x, s.y, last.vx, last.vy, s.vx, s.vy)
      end
    end
    local sp = s.vx * s.vx + s.vy * s.vy
    if not r.safe and sp < 0.5 then r.safe = t; r.safepos = F("%.0f,%.0f", s.x, s.y) end
    if not r.rest and s.lie ~= 0 then r.rest = t; r.restpos = F("%.0f,%.0f", s.x, s.y) end
    for _, th in ipairs(lab.things()) do
      if th.type == 4 and not r.fuse then r.fuse = t end
    end
    if r.fuse and not r.boom then
      local any = false
      for _, th in ipairs(lab.things()) do if th.type == 4 then any = true end end
      if not any then r.boom = t end
    end
    for i = 0, 1 do if lab.p(i).dead and not r["d" .. i] then r["d" .. i] = t end end
    if o.each then o.each(t, lab, s, r) end
    last = s
  end })
  r.final = last
  r.str = function()
    local s = table.concat(ev, " ")
    if r.safe then s = s .. F(" | harmless t%d@%s", r.safe, r.safepos) end
    if r.rest then s = s .. F(" | lies t%d@%s", r.rest, r.restpos) end
    if r.gone then s = s .. F(" | GONE t%d@%s", r.gone, r.gonepos) end
    if r.fuse then s = s .. F(" | mine fuse t%d", r.fuse) end
    if r.boom then s = s .. F(" boom t%d", r.boom) end
    if r.d0 then s = s .. F(" | p0 dead t%d", r.d0) end
    if r.d1 then s = s .. F(" | p1 dead t%d", r.d1) end
    if not r.gone then s = s .. F(" | end %.0f,%.0f v%.2f,%.2f", last.x, last.y, last.vx, last.vy) end
    return s
  end
  return r
end

return function(lab)
  T = lab.include("tl"); F = T.F
  local function N(tag, r) lab.note(tag .. ": " .. r.str()) end

  lab.section("A wall: horizontal shots into the right wall at y 100 (x0 1000), speed sweep; and the left wall")
  for _, v in ipairs({ 0.8, 1, 1.5, 2, 3, 4, 5, 6, 8 }) do
    N(F("A1 right wall vx %.1f vy 0", v), fire(lab, 1000, 100, v, 0, 200))
  end
  for _, vy in ipairs({ -3, -1, 1, 3 }) do
    N(F("A2 right wall vx 4 vy %d", vy), fire(lab, 1010, 90, 4, vy, 200))
  end
  N("A3 left wall vx -4 vy -1 from 600,120", fire(lab, 600, 120, -4, -1, 200))
  N("A4 right wall low vx 4 vy 0 at y 140", fire(lab, 1010, 140, 4, 0, 200))

  lab.section("B floor: drops at (760? no: 900) with vx 3 and vy sweep; vertical drops")
  for _, vy in ipairs({ 0.3, 0.5, 1, 2, 3, 4, 5, 6 }) do
    N(F("B1 floor vx 3 vy %.1f from 880,130", vy), fire(lab, 880, 130, 3, vy, 300))
  end
  for _, vy in ipairs({ 1, 3, 6 }) do
    N(F("B2 floor vx 0 vy %d from 900,120", vy), fire(lab, 900, 120, 0, vy, 300))
  end
  N("B3 skid vx 4 vy 0 at y 143 (on the floor line) from 880", fire(lab, 880, 143, 4, 0, 300))
  N("B4 skid vx 4 vy 0 at y 150 (lying height) from 880", fire(lab, 880, 150, 4, 0, 300))

  lab.section("C ceiling (x<720, y 32): upward shots")
  for _, vy in ipairs({ -1, -2, -4, -6 }) do
    N(F("C1 ceiling vx 2 vy %d from 640,60", vy), fire(lab, 640, 60, 2, vy, 300))
  end
  N("C2 ceiling vx 4 vy -5 from 560,120 (long)", fire(lab, 560, 120, 4, -5, 300))
  N("C3 hanging spike x592..608 y32..48: vx 0 vy -4 from 600,90", fire(lab, 600, 90, 0, -4, 200))
  N("C4 hanging spike side: vx 4 vy 0 from 570,40", fire(lab, 570, 40, 4, 0, 200))
  N("C5 ceiling edge x 720: vx 3 vy -4 from 700,60 (corner)", fire(lab, 700, 60, 3, -4, 200))

  lab.section("D floating block x912..928 y80..96: faces and corners")
  N("D1 left face vx 4 vy 0 y 88 from 880", fire(lab, 880, 88, 4, 0, 200))
  N("D2 underside vx 0 vy -4 x 920 from y 130", fire(lab, 920, 130, 0, -4, 200))
  N("D3 top vx 0 vy 3 x 920 from y 50", fire(lab, 920, 50, 0, 3, 200))
  for _, y in ipairs({ 76, 78, 80, 81, 82, 84, 92, 94, 95, 96, 97, 98, 100 }) do
    N(F("D4 graze at y %d vx 4 vy 0 from 880", y), fire(lab, 880, y, 4, 0, 200))
  end
  for _, dx in ipairs({ -4, -2, 0, 2, 4 }) do
    N(F("D5 diag corner top-left: vx 3 vy 3, aimed at 912%+d,80", dx), fire(lab, 912 + dx - 30, 50, 3, 3, 200))
    N(F("D6 diag corner bottom-left: vx 3 vy -3, aimed at 912%+d,96", dx), fire(lab, 912 + dx - 30, 126, 3, -3, 200))
  end

  lab.section("E pillar x848..864 y96..144 (3 tiles high, 1 wide)")
  for _, y in ipairs({ 92, 94, 96, 98, 100, 120, 140 }) do
    N(F("E1 into pillar vx 4 vy 0 y %d from 820", y), fire(lab, 820, y, 4, 0, 200))
  end
  N("E2 lands on the pillar top: vx 1 vy 2 from 845,70", fire(lab, 845, 70, 1, 2, 200))
  N("E3 lands on the pillar top fast: vx 3 vy 1 from 830,80", fire(lab, 830, 80, 3, 1, 200))
  N("E4 from the right side vx -4 at y 120 from 900", fire(lab, 900, 120, -4, 0, 200))

  lab.section("F platforms: solid x656..704 y96..112, one-way x944..992 y96..112")
  N("F1 one-way from below vx 1 vy -4 from 960,140", fire(lab, 960, 140, 1, -4, 200))
  N("F2 one-way from above vx 1 vy 2 from 960,70", fire(lab, 960, 70, 1, 2, 200))
  N("F3 one-way side vx 4 vy 0 y 104 from 920", fire(lab, 920, 104, 4, 0, 200))
  N("F4 one-way: slides off the edge vx 3 vy 0 at 960,95", fire(lab, 960, 95, 3, 0, 200))
  N("F5 solid platform from below vx 1 vy -4 from 680,140", fire(lab, 680, 140, 1, -4, 200))
  N("F6 solid platform side vx -4 y 104 from 740", fire(lab, 740, 104, -4, 0, 200))
  N("F7 solid platform edge roll-off vx -2 vy 0 at 690,95", fire(lab, 690, 95, -2, 0, 200))

  lab.section("G hazards: water x992..1024, spikes x560..592, mine x608..624")
  N("G1 water drop vx 0 vy 3 at 1008,120", fire(lab, 1008, 120, 0, 3, 200))
  N("G2 water skim vx 4 vy 0 at y 143 from 960", fire(lab, 960, 143, 4, 0, 200))
  N("G3 water slow skim vx 1 at y 150 from 985", fire(lab, 985, 150, 1, 0, 200))
  N("G4 spikes drop vx 0 vy 3 at 576,120", fire(lab, 576, 120, 0, 3, 200))
  N("G5 spikes skid vx -4 at y 143 from 620", fire(lab, 620, 143, -4, 0, 200))
  N("G6 mine drop vx 0 vy 3 at 616,120", fire(lab, 616, 120, 0, 3, 200))
  N("G7 mine slide over vx -2 vy 0 at y 143 from 650", fire(lab, 650, 143, -2, 0, 200))
  N("G8 mine low drop vx 0 vy 0.3 at 616,140 (bounce < 0.3?)", fire(lab, 616, 140, 0, 0.3, 200))
  N("G9 mine drop vx 1.5 vy 2 at 600,120", fire(lab, 600, 120, 1.5, 2, 200))
  -- G10: blast throws a lying sword: first sword dropped onto the mine, second lies at dx
  for _, dx in ipairs({ -30, -20, -12, 12, 20, 30, 40 }) do
    local r2
    local r = fire(lab, 616, 120, 0, 3, 200, { pre = function(lab)
      local p2 = lab.spawn_sword(616 + dx, 140, 0, 0, 0)
      lab.poke(p2, 0x89, "u8", 0)
      lab.run(20, nil, nil, { log = false })
      r2 = p2
    end, each = function(t, lab, s, rr)
      local q = T.sread(lab, r2)
      local sp = math.sqrt(q.vx * q.vx + q.vy * q.vy)
      if q.active ~= 0 and sp > (rr.m2 or 0) then rr.m2 = sp; rr.m2s = F("t%d %.0f,%.0f v%.2f,%.2f lethal=%s", t, q.x, q.y, q.vx, q.vy, tostring(sp >= 0.707 and q.cd == 0)) end
      if q.active ~= 0 then rr.f2 = F("%.0f,%.0f", q.x, q.y) end
    end })
    lab.note(F("G10 lying sword at dx %+d from the mine: max speed %s; end %s || dropper: %s", dx, r.m2s or "-", r.f2 or "-", r.str()))
  end

  lab.section("H sword vs sword")
  -- flying into a lying sword
  for _, v in ipairs({ 1.5, 3, 5 }) do
    local q
    local r = fire(lab, 860 - 60, 146, v, 0, 200, { pre = function(lab)
      q = lab.spawn_sword(880, 140, 0, 0, 0); lab.poke(q, 0x89, "u8", 0); lab.run(20, nil, nil, { log = false })
      -- the flying one is spawned after: x 800? we spawn at 800 y 146
    end, each = function(t, lab, s, rr)
      local b = T.sread(lab, q)
      if b.active ~= 0 and (math.abs(b.vx) > 0.01 or math.abs(b.vy) > 0.2) and not rr.moved then rr.moved = F("t%d v%.2f,%.2f", t, b.vx, b.vy) end
      if b.active ~= 0 then rr.qend = F("%.0f,%.0f", b.x, b.y) end
    end })
    lab.note(F("H1 flying vx %.1f at floor level into a lying sword at 880: lying one moved %s end %s || flyer: %s", v, r.moved or "never", r.qend or "-", r.str()))
  end
  -- head-on in the air, same height and offsets
  for _, dy in ipairs({ 0, 2, 4, 6, 8, 10 }) do
    local q
    local r = fire(lab, 860, 80, 4, 0, 120, { pre = function(lab)
      q = lab.spawn_sword(960, 80 + dy, -4, 0, 1); lab.poke(q, 0x89, "u8", 0)
    end, each = function(t, lab, s, rr)
      local b = T.sread(lab, q)
      if b.active ~= 0 and not rr.qhit and math.abs(b.vx + 4) > 0.01 then rr.qhit = F("t%d %.0f,%.0f v%.2f,%.2f", t, b.x, b.y, b.vx, b.vy) end
    end })
    lab.note(F("H2 head-on dy %d: other %s || first: %s", dy, r.qhit or "untouched", r.str()))
  end
  -- crossing: one slow (speed^2 < 2) one fast
  for _, v2 in ipairs({ 0.5, 1.0, 1.5, 2.0 }) do
    local q
    local r = fire(lab, 860, 80, 4, 0, 120, { pre = function(lab)
      q = lab.spawn_sword(920, 80, -v2, 0, 1); lab.poke(q, 0x89, "u8", 0)
    end, each = function(t, lab, s, rr)
      local b = T.sread(lab, q)
      if b.active ~= 0 and not rr.qhit and math.abs(b.vx + v2) > 0.01 then rr.qhit = F("t%d %.0f,%.0f v%.2f,%.2f", t, b.x, b.y, b.vx, b.vy) end
    end })
    lab.note(F("H3 fast 4 vs slow %.1f head-on: slow %s || fast: %s", v2, r.qhit or "untouched", r.str()))
  end
  -- overtaking: same direction
  do
    local q
    local r = fire(lab, 800, 80, 5, 0, 120, { pre = function(lab)
      q = lab.spawn_sword(830, 80, 2, 0, 1); lab.poke(q, 0x89, "u8", 0)
    end, each = function(t, lab, s, rr)
      local b = T.sread(lab, q)
      if b.active ~= 0 and not rr.qhit and math.abs(b.vx - 2) > 0.01 then rr.qhit = F("t%d %.0f,%.0f v%.2f,%.2f", t, b.x, b.y, b.vx, b.vy) end
    end })
    lab.note(F("H4 overtake 5 behind 2: slow %s || fast: %s", r.qhit or "untouched", r.str()))
  end

  lab.section("I corpse")
  do
    local r = fire(lab, 740, 135, -4, 0, 120, { pre = function(lab)
      lab.place(0, { x = 700, facing = 1, sword = false }); lab.run(3, nil, nil, { log = false })
      lab.kill(0); lab.run(30, nil, nil, { log = false }); T.clear_swords(lab)
    end })
    lab.note("I1 through a corpse at 700: " .. r.str())
  end
end
