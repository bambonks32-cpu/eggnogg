-- Every way to meet a mine: does it light, when, who dies. ENV=hazards (mine tile x 576..592, centre 584)
return function(lab)
  local C = lab.include("common")
  local MX, FL = 584, 143.85
  local function trial(name, who, setup, n, inp)
    lab.reset()
    local other = 1 - who
    lab.place(other, { x = 820, facing = -1 })
    lab.run(1, nil, nil, { log = false })
    setup(who)
    local lit, died, sx
    local i0 = who == 0 and inp or nil
    local i1 = who == 1 and inp or nil
    lab.run(n, i0, i1, { log = false, each = function(t)
      if not lit and C.thing(lab, 4) then lit = t sx = lab.p(who).x end
      if not died and lab.p(who).dead then died = t end
    end })
    lab.note(("%-44s p%d: lit=%s (x=%s) died=%s"):format(name, who, tostring(lit), sx and ("%.1f"):format(sx) or "-", tostring(died)))
  end
  lab.section("player arrivals")
  for who = 0, 1 do
    for _, x0 in ipairs({ 568, 560, 540, 500, 420 }) do
      trial(("walk/run right from x=%d"):format(x0), who, function(w) lab.place(w, { x = x0, facing = 1 }) end, 120, "right")
    end
    trial("walk left from x=600 (other side)", who, function(w) lab.place(w, { x = 600, facing = -1 }) end, 120, "left")
    trial("walk left from x=640", who, function(w) lab.place(w, { x = 640, facing = -1 }) end, 120, "left")
    trial("back onto it (face left, hold right) x=566", who, function(w) lab.place(w, { x = 566, facing = -1 }) end, 120, "right")
    trial("tap right 1 tick from x=575", who, function(w) lab.place(w, { x = 575, facing = 1 }) end, 120, { { 1, 1, "right" } })
    trial("placed standing on it", who, function(w) lab.place(w, { x = MX, facing = 1 }) end, 120, nil)
    trial("placed on its edge x=576.5", who, function(w) lab.place(w, { x = 576.5, facing = 1 }) end, 120, nil)
    trial("placed x=575.5 (1 px short of tile)", who, function(w) lab.place(w, { x = 575.5, facing = 1 }) end, 120, nil)
    trial("placed x=592.5 (just past tile)", who, function(w) lab.place(w, { x = 592.5, facing = 1 }) end, 120, nil)
    trial("placed x=591.5", who, function(w) lab.place(w, { x = 591.5, facing = 1 }) end, 120, nil)
    trial("jump in place on it (lands back)", who, function(w) lab.place(w, { x = MX, facing = 1 }) end, 120, { { 1, 1, "jump" } })
    for _, h in ipairs({ 2, 8, 24, 48, 80 }) do
      trial(("fall onto it from h=%d"):format(h), who, function(w) lab.place(w, { x = MX, y = FL - h, vx = 0, vy = 0, facing = 1 }) end, 120, nil)
    end
    trial("run from 500 and jump at 560 (over it)", who, function(w) lab.place(w, { x = 500, facing = 1 }) end, 120, function(t) local p = lab.p(who)
      if p.x < 560 then return "right" end if p.x < 563 then return "right+jump" end return p.grounded and "" or "right" end)
    trial("run from 420, slide (down+jump) at 560", who, function(w) lab.place(w, { x = 420, facing = 1 }) end, 120, function(t) local p = lab.p(who)
      if p.x < 555 then return "right" end return "down+jump" end)
    trial("duck at 570 then hold down+right", who, function(w) lab.place(w, { x = 570, facing = 1 }) end, 120, { { 1, 120, "down" }, { 3, 3, "jump" }, { 6, 120, "right" } })
    trial("hold down+right from 565 (crawl?)", who, function(w) lab.place(w, { x = 565, facing = 1 }) end, 120, "down+right")
  end
  lab.section("corpses")
  trial("corpse: killed while running at 560", 0, function(w) lab.place(w, { x = 540, vx = 2.5, facing = 1 }) lab.run(3, "right", nil, { log = false }) lab.kill(0) end, 120, nil)
  trial("corpse: killed standing on the mine", 0, function(w) lab.place(w, { x = 700, facing = 1 }) lab.run(2, nil, nil, { log = false }) lab.place(0, { x = MX }) lab.kill(0) end, 120, nil)
  trial("corpse dropped from h=40 above mine", 0, function(w) lab.place(w, { x = MX, y = FL - 40, vx = 0, vy = 0 }) lab.kill(0) end, 120, nil)
  trial("corpse dropped from h=10 above mine", 0, function(w) lab.place(w, { x = MX, y = FL - 10, vx = 0, vy = 0 }) lab.kill(0) end, 120, nil)
  -- swords
  lab.section("swords")
  local function strial(name, x, y, vx, vy)
    lab.reset()
    lab.place(0, { x = 760 }) lab.place(1, { x = 820 })
    lab.run(1, nil, nil, { log = false })
    local s = lab.spawn_sword(x, y, vx, vy, 0)
    lab.poke(s, 0x89, "u8", 0)
    local lit
    lab.run(150, nil, nil, { log = false, each = function(t) if not lit and C.thing(lab, 4) then lit = t end end })
    lab.note(("%-44s lit=%s"):format(name, tostring(lit)))
  end
  for _, vy in ipairs({ 0, 0.2, 0.3, 0.35, 0.5, 1, 2, 4 }) do
    strial(("sword dropped on mine, vy=%.2f from 2 px up"):format(vy), MX, FL - 2, 0, vy)
  end
  for _, h in ipairs({ 1, 2, 4, 8, 16 }) do
    strial(("sword released from rest h=%d above mine"):format(h), MX, FL - h, 0, 0)
  end
  strial("sword sliding along floor over mine vx=3", 560, FL, 3, 0)
  strial("sword sliding along floor over mine vx=1", 570, FL, 1, 0)
  strial("sword flying over mine 10 px up vx=4", 540, FL - 10, 4, -0.3)
  strial("sword bouncing on floor 1 tile left of mine", MX - 16, FL - 20, 0, 0)
  strial("sword bouncing on floor 8 px left of tile", 568, FL - 20, 0, 0)
  strial("sword bouncing at x=574 (2 px short)", 574, FL - 20, 0, 0)
  strial("sword hitting wall? (none) diag onto mine", 560, FL - 30, 1.5, 1)
  -- adjacent mines: does one blast set off its neighbour?
  lab.section("mine vs mine")
  lab.reset() lab.place(0, { x = 760 }) lab.place(1, { x = 820 }) lab.run(1, nil, nil, { log = false })
  C.trigger(648, 150)
  local n4 = 0
  lab.run(120, nil, nil, { log = false, events = true, things = true })
  lab.note("direct trigger of mine A (648): see events above for a second fuse")
  lab.reset() lab.place(0, { x = 760 }) lab.place(1, { x = 820 }) lab.run(1, nil, nil, { log = false })
  C.trigger(648, 150) C.trigger(664, 150)
  local blasts = {}
  local prev = 2
  lab.run(80, nil, nil, { log = false, each = function(t) local c = #C.things(lab, 4) if c < prev then blasts[#blasts + 1] = t end prev = c end })
  lab.note("both triggered same tick: fuse things vanish on ticks " .. table.concat(blasts, ","))
end
