-- Block G1: openers and traps against the built-in CPU (player 1, flag 0x55A184), 20+ variations each
local C
local function cpu() lab_.poke(0x55A184, 0, "u32", 1) end
local function setup(gap, o)
  o = o or {}
  lab_.reset(); cpu()
  local x0 = math.floor(792 - gap / 2)
  lab_.place(0, { x = x0, facing = 1, sword = true }); lab_.place(1, { x = x0 + gap, facing = -1, sword = o.s1 ~= false })
  lab_.run(o.settle or 20, nil, nil, { log = false })
end
local function dyn(f) return f end
return function(lab)
  lab_ = lab
  C = lab.include("s2_common"); C.setup(lab)
  lab.section("G0 CPU idle behaviour: guard angle of the CPU over 120 ticks with p0 idle at gap 40, and vs p0 holding up")
  setup(40)
  local g = {}
  lab.run(60, "up", nil, { log = false, each = function(t) if t % 5 == 0 then g[#g + 1] = ("%.0f"):format(C.guard(1)) end end })
  lab.note("G0 CPU guard while p0 holds up: " .. table.concat(g, " "))
  setup(40); g = {}
  lab.run(60, C.sched({ { 1, 20, "up" }, { 21, 40, "down" } }), nil, { log = false, each = function(t) if t % 3 == 0 then g[#g + 1] = ("%.0f"):format(C.guard(1)) end end })
  lab.note("G0 CPU guard while p0 holds up 1-20 then down 21-40 (every 3 ticks): " .. table.concat(g, " "))
  local tests = {
    { "high fleche (right+up, tap t6)", function(i) return 60 + 4 * i end, function() return C.sched({ { 1, 200, "right+up" }, { 6, 6, "attack" } }) end },
    { "low fleche (right+down, tap t6)", function(i) return 60 + 4 * i end, function() return C.sched({ { 1, 200, "right+down" }, { 6, 6, "attack" } }) end },
    { "fleche mid->low switch after tap (m08)", function(i) return 60 + 4 * i end, function() return C.sched({ { 1, 200, "right" }, { 6, 6, "attack" }, { 8, 200, "down" } }) end },
    { "fleche mid->high switch after tap", function(i) return 60 + 4 * i end, function() return C.sched({ { 1, 200, "right" }, { 6, 6, "attack" }, { 8, 200, "up" } }) end },
    { "glide stab high at gap<=40", function(i) return 80 + 6 * i end, function()
      local fired = false
      return function(t, lab) if fired then return "up" end; if lab.p(1).x - lab.p(0).x <= 40 then fired = true; return "up+attack" end; return "right+up" end end },
    { "glide stab mid then switch low", function(i) return 80 + 6 * i end, function()
      local ft
      return function(t, lab) if ft then return (t >= ft + 2) and "down" or "" end; if lab.p(1).x - lab.p(0).x <= 40 then ft = t; return "attack" end; return "right" end end },
    { "stand stab mid, switch to low 2 ticks after", function(i) return 28 + i end, function() return C.sched({ { 1, 1, "attack" }, { 3, 99, "down" } }) end },
    { "stand stab mid, switch to high 2 ticks after", function(i) return 28 + i end, function() return C.sched({ { 1, 1, "attack" }, { 3, 99, "up" } }) end },
    { "run throw flat", function(i) return 80 + 10 * i end, function() return C.sched({ { 1, 200, "right" }, { 2, 18, "attack" } }) end },
    { "run throw down (wind-up 14-15)", function(i) return 80 + 10 * i end, function() return C.sched({ { 1, 200, "right" }, { 2, 18, "attack" }, { 15, 16, "down" } }) end },
    { "run throw down from t22 (mapruns)", function(i) return 50 + 4 * i end, function() return C.sched({ { 1, 200, "right" }, { 22, 40, "attack" }, { 22, 40, "down" } }) end },
    { "jump-in low (jump t1, attack t10)", function(i) return 30 + 3 * i end, function() return C.sched({ { 1, 200, "right+down" }, { 1, 1, "jump" }, { 10, 10, "attack" } }) end },
    { "empty jump, low stab on landing", function(i) return 30 + 2 * i end, function()
      local air, landed = false, nil
      return function(t, lab) local p = lab.p(0); if t == 1 then return "right+jump" end
        if not p.grounded then air = true end
        if air and p.grounded and not landed then landed = t end
        if landed then return (t == landed + 4) and "down+attack" or "down" end
        return "right" end end },
    { "cross-up: jump over, turn-stab on landing", function(i) return 14 + i end, function()
      local air, landed = false, nil
      return function(t, lab) local p = lab.p(0); if t == 1 then return "right+jump" end
        if not p.grounded then air = true end
        if air and p.grounded and not landed then landed = t end
        if landed then return (t == landed) and "left+attack" or "" end
        return "right" end end },
    { "press disarm: walk to gap<=20, up, attack 4 later", function(i) return 30 + 2 * i end, function()
      local pt
      return function(t, lab) if pt then return (t == pt + 3) and "up+attack" or "up" end
        if lab.p(1).x - lab.p(0).x <= 20 then pt = t; return "up" end; return "right" end end },
    { "press disarm then stab (low) when it ends", function(i) return 30 + 2 * i end, function()
      local pt
      return function(t, lab) if pt then if t == pt + 3 then return "up+attack" end; if t >= pt + 28 and t <= pt + 32 then return "down" end; if t == pt + 33 then return "down+attack" end; return (t < pt + 28) and "up" or "down" end
        if lab.p(1).x - lab.p(0).x <= 20 then pt = t; return "up" end; return "right" end end },
    { "walk-in mid (skewer)", function(i) return 30 + 2 * i end, function() return "right" end },
    { "slide under (run, slide at gap<=50), stab back at slide end", function(i) return 100 + 4 * i end, function()
      local st
      return function(t, lab) if st then if t == st + 17 then return "left+attack" end; return (t < st + 16) and "right+down" or "" end
        if lab.p(1).x - lab.p(0).x <= 50 then st = t; return "right+down+jump" end; return "right" end end },
  }
  lab.section("G1 openers vs the CPU: success = CPU dead and p0 alive; 20 start gaps each")
  for _, T in ipairs(tests) do
    local ok, outs = 0, {}
    for i = 0, 19 do
      local gap = T[2](i)
      setup(gap)
      local r = C.trial(240, T[3](), nil)
      if r.d1 and not r.d0 then ok = ok + 1 end
      outs[#outs + 1] = gap .. ":" .. C.oc(r)
    end
    lab.note(("G1 %-48s %2d/20  %s"):format(T[1], ok, table.concat(outs, " ")))
  end
end
