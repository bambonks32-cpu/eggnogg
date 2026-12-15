-- Water (deep W, shallow w), pit, waterfall, chandelier, spinny, tentacles. MAP=maps/hzB
-- centre room x0=528: W pool x 560..640 (rows 9-11), pit 640..672, '@' 672..688, ww 688..720 (row 9),
-- waterfall col 22 x 880..896 rows 2-8, C col 25 (928..944,y32..48), c col 28, A col 11 row 7 (704..720, y112..128),
-- tentacles s col 24 (912..928), t col 27 (960..976), T col 30 (1008..1024), standing on row 8 (y 128..144).
return function(lab)
  local C = lab.include("common")
  local FL = 143.85
  lab.section("tiles")
  local rt = mod.game.room_tiles(1)
  for r = 0, 11 do local s = {} for c = 0, 32 do s[#s + 1] = ("%02x"):format(rt.ids[r * 33 + c + 1]) end lab.note(table.concat(s, " ")) end
  local function setup(who, f)
    lab.reset()
    lab.place(1 - who, { x = 800, facing = -1 })
    lab.run(1, nil, nil, { log = false })
    f()
  end
  local function go(who, n, inp)
    local died, dx, dy, maxy
    local i0, i1 = nil, nil
    if who == 0 then i0 = inp else i1 = inp end
    local minx, maxx = 1e9, -1e9
    lab.run(n, i0, i1, { log = false, each = function(t)
      local p = lab.p(who)
      if not died and p.dead then died, dx, dy = t, p.x, p.y end
    end })
    return died, dx, dy
  end
  local function t(name, who, x0, f, n, inp, y0)
    setup(who, function() lab.place(who, { x = x0, y = y0, from_y = 100, facing = f, vx = 0, vy = 0 }) end)
    local d, dx, dy = go(who, n, inp)
    local p = lab.p(who)
    lab.note(("%-50s p%d: %s end x=%.1f y=%.1f st=%d leader=%s"):format(name, who, d and ("DIED t=%d at %.1f,%.2f"):format(d, dx, dy) or "survived", p.x, p.y, p.state, tostring(lab.leader())))
  end
  lab.section("deep water W (x 560..640, top y 144)")
  for who = 0, 1 do
    t("walk right from 540 into W", who, 540, 1, 60, "right")
    t("walk left from 700 over pit... into W? (pit first)", who, 700, -1, 60, "left")
    t("placed at x=562 on W surface", who, 562, 1, 30, nil, FL)
    t("placed at x=559 (left of W)", who, 559, 1, 30, nil, FL)
    t("placed at x=561", who, 561, 1, 30, nil, FL)
    t("jump from 548 running (jump at 554)", who, 530, 1, 80, function(tk) local p = lab.p(who) if p.x < 554 then return "right" end if p.x < 557 then return "right+jump" end return "right" end)
    t("fall into W from y=100 at x=600", who, 600, 1, 60, nil, 100)
    t("slide into W from run (down+jump at 548)", who, 470, 1, 80, function(tk) local p = lab.p(who) if p.x < 548 then return "right" end return "down+jump" end)
  end
  lab.section("pit (x 640..672, no floor)")
  for who = 0, 1 do
    t("placed over pit at 656, falls", who, 656, 1, 60, nil, 120)
    t("walk left from 684 into the pit", who, 684, -1, 60, "left")
  end
  setup(0, function() lab.place(0, { x = 656, y = 120, vx = 0, vy = 0 }) end)
  local last
  lab.run(40, nil, nil, { log = false, each = function(tk) local p = lab.p(0) if not p.dead then last = ("t=%d y=%.2f"):format(tk, p.y) end end })
  lab.note("pit: last live tick " .. tostring(last))
  lab.section("shallow water w (x 688..720, top 144, solid below)")
  for who = 0, 1 do
    t("walk right from 678 into w", who, 678, 1, 60, "right")
    t("walk left from 730 into w", who, 730, -1, 60, "left")
    t("jump over w: from 676, jump at x>=682 holding right", who, 676, 1, 60, function(tk) local p = lab.p(who) if p.x < 682 then return "right" end if p.x < 685 then return "right+jump" end return "right" end)
  end
  setup(0, function() lab.place(0, { x = 676, vx = 0, facing = 1 }) end)
  lab.section("w death rows")
  lab.run(20, "right", nil)
  lab.section("waterfall, chandelier, tentacles: walk right from 860 to 1040 and back")
  for who = 0, 1 do
    setup(who, function() lab.place(who, { x = 860, facing = 1 }) lab.place(1 - who, { x = 600, from_y = 0 }) end)
    local ys, died = {}, nil
    local i = function(tk) if tk < 80 then return "right" else return "left" end end
    lab.run(160, who == 0 and i or nil, who == 1 and i or nil, { log = false, each = function(tk) local p = lab.p(who) if p.dead and not died then died = tk end if tk % 10 == 0 then ys[#ys + 1] = ("%.0f/%.2f"):format(p.x, p.y) end end })
    lab.note(("p%d walk through: died=%s path %s"):format(who, tostring(died), table.concat(ys, " ")))
  end
  -- jump into the chandelier / tentacle tops / waterfall
  for _, x in ipairs({ 888, 920, 936, 968, 984, 1016 }) do
    setup(0, function() lab.place(0, { x = x, facing = 1 }) end)
    local r = C.track(lab, 0, 60, { { 1, 1, "jump" } })
    lab.note(("jump at x=%d: apex feet y %.2f died=%s"):format(x, r.miny, tostring(r.died)))
  end
  -- spinny A at x 704..720, y 112..128: stand on the w? no: approach from the left at height
  for _, y in ipairs({ 112, 120, 128 }) do
    setup(0, function() lab.place(0, { x = 690, y = y, vx = 2, vy = -0.5, facing = 1 }) end)
    local r = C.track(lab, 0, 30, "right")
    lab.note(("fly through spinny at feet y=%d: died=%s at %s,%s end x=%.1f"):format(y, tostring(r.died), C.f(r.dx), C.f(r.dy), r.x))
  end
  -- swords into water and waterfall
  lab.section("swords")
  local function sw(name, x, y, vx, vy)
    lab.reset() lab.place(0, { x = 760 }) lab.place(1, { x = 800 }) lab.run(1, nil, nil, { log = false })
    local s = lab.spawn_sword(x, y, vx, vy, 0) lab.poke(s, 0x89, "u8", 0)
    local gone, rows = nil, {}
    lab.run(120, nil, nil, { log = false, each = function(tk)
      local q for _, th in ipairs(lab.things()) do if th.ptr == s and th.type == 2 then q = th end end
      if not q then if not gone then gone = tk end return end
      if tk % 6 == 0 then rows[#rows + 1] = ("%.0f,%.1f st%d v%.2f,%.2f"):format(q.x, q.y, q.state, q.vx, q.vy) end
    end })
    lab.note(("%s: gone=%s | %s"):format(name, tostring(gone), table.concat(rows, " ; ")))
  end
  sw("sword dropped into W", 600, 120, 0, 0)
  sw("sword thrown low into W", 548, 130, 3, 0)
  sw("sword dropped into w", 704, 120, 0, 0)
  sw("sword through waterfall", 860, 110, 3, -0.5)
  sw("sword into chandelier", 900, 40, 3, 0)
  sw("sword into spinny", 680, 120, 3, -0.2)
  sw("sword into pit", 656, 120, 0, 0)
end
