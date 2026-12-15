local C
local H = { none = "", up = "up", down = "down" }
return function(lab)
  C = lab.include("common"); C.setup(lab)
  -- p0 starts at x0 running right toward p1 standing at X1. p0 taps attack when gap <= G. hold r ticks.
  local function fleche_trial(G, r, o)
    o = o or {}
    lab.reset()
    lab.place(0, { x = 560, facing = 1, sword = true })
    lab.place(1, { x = o.x1 or 760, facing = o.f1 or -1, sword = o.s1 ~= false })
    lab.run(5, nil, o.g1, { log=false })
    local pressed, ptick
    local r2 = C.go(160, function(t, lab)
      local gap = lab.p(1).x - lab.p(0).x
      if not pressed and gap <= G and C.st(0) == "run" then pressed = t; ptick = t end
      if pressed and t < pressed + r then return (o.dir or "right") .. "+attack" end
      if pressed and o.after then return o.after end
      return "right"
    end, o.in1 or o.g1)
    return r2, ptick
  end
  lab.section("A fleche reach vs idle unarmed / mid guard / up / down: press when gap <= G (running ~2.0), tap; cell outcome")
  for _, tgt in ipairs({ "unarmed", "none", "up", "down" }) do
    lab.table("fleche vs " .. tgt, { 1, 7, 10, 14 }, lab.range(30, 80, 4), function(r, G)
      local rr = fleche_trial(G, r, { s1 = tgt ~= "unarmed", g1 = (tgt ~= "unarmed") and H[tgt] or nil })
      return C.oc(rr)
    end, { corner = "hold\\G" })
  end
  lab.section("A2 fleche with guard held during run: up / down (attacker), target mid guard, press at G")
  for _, ag in ipairs({ "up", "down" }) do
    lab.table("attacker holds " .. ag, { 1 }, lab.range(30, 80, 5), function(r, G)
      local rr = fleche_trial(G, r, { dir = "right+" .. ag })
      return C.oc(rr)
    end)
  end
  lab.section("A3 when does the running player stop? run toward a facing armed idle opponent, holding right only: state seq & gap")
  lab.reset(); lab.place(0, { x = 560, facing = 1, sword = true }); lab.place(1, { x = 760, facing = -1, sword = true })
  local r = C.go(140, "right", nil)
  lab.note("run in: p0 seq " .. C.seq(r, 0) .. " p1 " .. C.seq(r, 1) .. (" final gap %.1f d1=%s"):format(lab.p(1).x - lab.p(0).x, tostring(r.d1)))
  lab.section("B fleche vs standing stab: p1 stabs when gap <= S (p1 idle, mid), p0 fleche-taps at G")
  lab.table("fleche(rows G) vs counter-stab (cols S)", lab.range(40, 70, 6), lab.range(30, 70, 8), function(G, S)
    local rr = fleche_trial(G, 1, { in1 = function(t, lab) local gap = lab.p(1).x - lab.p(0).x; return (gap <= S and not C._s) and "attack" or "" end })
    return C.oc(rr)
  end, { corner = "G\\S" })
  lab.section("C running stab vs plain run-in: does the attacker die running into a standing stab? p1 taps attack when gap <= S")
  local row = {}
  for S = 30, 70, 4 do
    lab.reset(); lab.place(0, { x = 560, facing = 1, sword = true }); lab.place(1, { x = 760, facing = -1, sword = true })
    local done = false
    local rr = C.go(140, "right", function(t, lab) local gap = lab.p(1).x - lab.p(0).x; if gap <= S and not done then done = true; return "attack" end; return "" end)
    row[#row+1] = S .. "=" .. C.oc(rr)
  end
  lab.note(table.concat(row, " "))
  lab.section("D fleche trace from G=60 vs idle unarmed (positions)")
  local rr = fleche_trial(60, 1, { s1 = false })
  lab.note("seq " .. C.seq(rr, 0) .. " d1 " .. tostring(rr.d1))
  lab.section("E fleche air: jump then attack in air (armed) far from opponent: state seq, travel")
  for _, at in ipairs({ 1, 3, 8, 15, 25 }) do
    lab.reset(); lab.place(0, { x = 560, facing = 1, sword = true }); lab.place(1, { x = 960, facing = -1, sword = true })
    lab.run(30, "right", nil, { log=false })
    local x0 = lab.p(0).x
    local r3 = C.go(80, function(t) local s = "right"; if t == 1 then s = s .. "+jump" end; if t == 1 + at then s = s .. "+attack" end; return s end, nil)
    lab.note(("jump, attack %d ticks later: %s thrown=%d dx=%.1f"):format(at, C.seq(r3, 0), #C.loose_swords(), lab.p(0).x - x0))
  end
end
