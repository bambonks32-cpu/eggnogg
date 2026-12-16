-- s2_g_h: input leniency, pivots, air facing, edge cancels, cling re-grab, stutter, air-time cuts, body off a ledge, stairs search
return function(lab)
local C = lab.include("common"); C.init(lab)
local P, note, sec, f2, f3 = C.P, lab.note, lab.section, C.f2, C.f3
math.randomseed(99)
local function flat() C.box(0, 2, 32, 11, false); C.box(0, 9, 32, 11, true) end
C.BUILD = flat

sec("G1 slide input order from a full run (40 run ticks): down pressed on tick D, jump on tick J (relative to tick 41); outcome")
for _, sw in ipairs({false, true}) do
  local cells = {}
  for n = -6, 10 do -- n = J - D
    local D = 41 + math.max(0, -n); local J = D + n
    C.setup{ x = 560, y = C.FLOOR, sword = sw }
    local r = C.trace(41 + 30, function(t)
      local b = "right"
      if t >= D then b = b .. "+down" end
      if t == J then b = b .. "+jump" end
      return b end)
    local res = "run"
    for t = 41, #r do
      if r[t].st == "duck" then res = (math.abs(r[t].vx) > 1) and "SLIDE" or "duck"; break end
      if r[t].st == "jump" then res = "JUMP"; break end
    end
    cells[#cells+1] = ("n%+d:%s"):format(n, res)
  end
  note((sw and "armed " or "unarmed ") .. "(n = jump tick - down tick; down held from D on) " .. table.concat(cells, " "))
end
-- down released after a short tap
do local cells = {}
  for len = 1, 4 do for n = 0, 3 do
    C.setup{ x = 560, y = C.FLOOR, sword = false }
    local r = C.trace(70, function(t) local b = "right"; if t >= 41 and t < 41 + len then b = b .. "+down" end; if t == 41 + n then b = b .. "+jump" end; return b end)
    local res = "run"; for t = 41, #r do if r[t].st == "duck" then res = "SLIDE"; break end; if r[t].st == "jump" then res = "JUMP"; break end end
    cells[#cells+1] = ("down%dt/j+%d:%s"):format(len, n, res)
  end end
  note("down tapped len ticks from tick 41, jump at 41+n: " .. table.concat(cells, " "))
end

sec("H1 pivots from a full run right (40 t): on tick 41 press left+X together; facing / vx / outcome")
local function pv(sw, inp, hold)
  C.setup{ x = 640, y = C.FLOOR, sword = sw }
  local r = C.trace(41 + 60, function(t) if t <= 40 then return "right" end; if t == 41 then return inp end; return hold or "" end)
  local s = {}
  for _, k in ipairs({41, 42, 44, 48, 56}) do s[#s+1] = ("t%d:%s f%d vx%.2f"):format(k - 40, r[k].st, r[k].facing, r[k].vx) end
  local ld = C.land(r, 41)
  return table.concat(s, " ") .. (ld and ("; lands t%d at dx %.1f"):format(ld - 40, r[ld].x - r[40].x) or ("; end dx %.1f"):format(r[#r].x - r[40].x))
end
for _, sw in ipairs({false, true}) do
  local W = sw and "armed" or "unarmed"
  note(W .. " jump, hold right: " .. pv(sw, "right+jump", "right"))
  note(W .. " pivot jump left+jump, hold left: " .. pv(sw, "left+jump", "left"))
  note(W .. " pivot jump left+jump, then neutral: " .. pv(sw, "left+jump", ""))
  note(W .. " pivot slide left+down+jump, hold left+down: " .. pv(sw, "left+down+jump", "left+down"))
  note(W .. " pivot attack left+attack, then neutral: " .. pv(sw, "left+attack", ""))
  note(W .. " pivot attack left+attack, hold left: " .. pv(sw, "left+attack", "left"))
  note(W .. " release+attack (glide stab/kick): " .. pv(sw, "attack", ""))
end

sec("H2 facing in the air: standing jump right holding right, then hold left from air tick k; facing per tick")
for _, sw in ipairs({false, true}) do
  local out = {}
  for _, k in ipairs({1, 5, 10, 20}) do
    C.setup{ x = 700, y = C.FLOOR, sword = sw }
    local r = C.trace(40, function(t) if t == 1 then return "right+jump" end; return t < 1 + k and "right" or "left" end)
    local flip = C.first(r, function(p) return p.facing == -1 end)
    local ld = C.land(r)
    out[#out+1] = ("k%d: facing flips t%s (landing t%s)"):format(k, tostring(flip), tostring(ld))
  end
  note((sw and "armed " or "unarmed ") .. table.concat(out, " | "))
end

sec("H3 edge cancels: an action started at a 1-tile drop's edge vs the same on flat ground (state timeline, first tick a new jump works)")
local EDGE = 784
local function drop() C.box(0, 2, 32, 11, false); C.box(0, 10, 32, 11, true); C.box(0, 9, 15, 9, true) end
for _, case in ipairs({ {"slide", false, "right+down+jump", "right+down", 40}, {"stab", true, "attack", "", 6}, {"kick", false, "attack", "", 6}, {"fleche", true, "right+attack", "right", 20} }) do
  for _, geo in ipairs({"flat", "edge"}) do
    C.BUILD = geo == "flat" and flat or drop
    local name, sw, press, hold, startgap = case[1], case[2], case[3], case[4], case[5]
    local x0 = 600
    C.setup{ x = x0, y = geo == "flat" and C.FLOOR or C.FLOOR, sword = sw }
    local pt
    local r = C.trace(160, function(t, p)
      if not pt and p.x >= EDGE - startgap then pt = t; return press end
      if not pt then return "right" end
      return hold end)
    local seq, last = {}, nil
    for t = pt, #r do local s = r[t].st .. (r[t].col % 2 == 0 and "*" or ""); if s ~= last then seq[#seq+1] = (t - pt) .. ":" .. s; last = s end; if #seq > 9 then break end end
    -- first tick a jump press works after pt: probe
    local firstj
    for d = 1, 60 do
      C.setup{ x = x0, y = C.FLOOR, sword = sw }
      local pt2
      local r2 = C.trace(200, function(t, p)
        if not pt2 and p.x >= EDGE - startgap then pt2 = t; return press end
        if not pt2 then return "right" end
        if t == pt2 + d then return "jump" end
        return hold end)
      local got = false
      for t = pt2 + d, math.min(#r2, pt2 + d + 1) do if r2[t].vy < -2 then got = true end end
      if got then firstj = d; break end
    end
    note(("%s %s: %s | first working jump press at +%s"):format(name, geo, table.concat(seq, " "), tostring(firstj)))
  end
end
C.BUILD = flat

sec("H4 cling re-grab: hang on a 6-tile wall, hold down n ticks (still holding toward), release down: does it hang again, how far it slid")
local WALL = function() flat(); C.box(20, 3, 21, 8, true) end
C.BUILD = WALL
for _, n in ipairs({1, 3, 6, 10, 20, 30}) do
  C.setup{ x = 846, y = 70, sword = false, settle = 0 }
  local r = C.trace(60 + n + 40, function(t) if t < 40 then return "right" end; if t < 40 + n then return "right+down" end; return "right" end)
  local y0 = r[39].y
  local regrab = C.first(r, function(p, t) return t > 40 + n and math.abs(p.vy) < 0.01 and p.col % 2 == 0 end)
  note(("down %d t: hang y %.1f -> %s, wj count %d, grounded at end %s"):format(n, y0, regrab and ("re-hang at y %.1f (t+%d after release), slid %.1f"):format(r[regrab].y, regrab - 40 - n, r[regrab].y - y0) or "no re-hang", r[#r].wj, tostring(r[#r].col % 2 == 1)))
end
-- after a re-grab: are wall jumps still all three available?
do C.setup{ x = 846, y = 70, sword = false, settle = 0 }
  local r = C.trace(120, function(t) if t < 40 then return "right" end; if t < 50 then return "right+down" end; if t == 60 or t == 76 or t == 92 then return "right+jump" end; return "right" end)
  local vys = {}; for t = 2, #r do if r[t].vy < r[t-1].vy - 1 then vys[#vys+1] = ("t%d vy%.2f"):format(t, r[t].vy) end end
  note("after a down-slide re-grab, three presses give: " .. table.concat(vys, ", "))
end
C.BUILD = flat

sec("H5 stutter steps: hold right with a 1-tick release every n ticks (or a 1-tick reverse); distance in 120 ticks from standstill")
for _, sw in ipairs({false}) do
  local out = {}
  C.setup{ x = 560, y = C.FLOOR, sword = sw }
  local r = C.trace(120, function() return "right" end); out[#out+1] = ("hold:%.1f"):format(r[120].x - 560)
  for _, n in ipairs({4, 8, 16, 32}) do
    for _, kind in ipairs({"", "left", "down", "up", "jumpdown"}) do
      C.setup{ x = 560, y = C.FLOOR, sword = sw }
      local r2 = C.trace(120, function(t) if t % n == 0 then return kind == "jumpdown" and "right+up" or kind end; return "right" end)
      out[#out+1] = ("n%d/%s:%.1f"):format(n, kind == "" and "none" or kind, r2[120].x - 560)
    end
  end
  note(table.concat(out, " "))
end

sec("H6 does an air attack shorten a jump? standing jump (no dir) and running jump: attack at air tick k; air ticks")
for _, sw in ipairs({false, true}) do
  local out = {}
  for _, k in ipairs({0, 1, 5, 10, 15, 20, 25, 30}) do
    C.setup{ x = 640, y = C.FLOOR, sword = sw }
    local r = C.trace(70, function(t) if t == 1 then return "jump" end; if k > 0 and t == 1 + k then return "attack" end; return "" end)
    local ld = C.land(r)
    out[#out+1] = ("k%d:%s"):format(k, tostring(ld and ld - 1))
  end
  note((sw and "armed " or "unarmed ") .. "standing jump + attack at k: air ticks " .. table.concat(out, " "))
end

sec("F6 pushing a body off a ledge (3-tile ledge, edge 784): opponent idle at 776, pusher touching from the left; does he fall?")
local function ledge() C.box(0, 2, 32, 11, false); C.box(0, 11, 32, 11, true); C.box(0, 8, 15, 11, true) end
C.BUILD = ledge
for _, o in ipairs({ {"unarmed", false, -1}, {"unarmed_away", false, 1}, {"armed", true, -1} }) do
  C.setup{ x = 762, y = 127.85, sword = false, opp = { x = 774, y = 127.85, facing = o[3], sword = o[2] } }
  C.rec_o = true
  local r = C.trace(120, function() return "right" end)
  local fall = C.first(r, function(p) return p.o.col % 2 == 0 end)
  local fin = r[#r]
  note(("%s: opponent leaves the ledge at t%s (pusher x %.1f, state %s), end opp y %.1f pusher y %.1f %s"):format(o[1], tostring(fall), fall and r[fall].x or 0, fall and r[fall].st or "-", fin.o.y, fin.y, C.died(r) and "PUSHER DIED" or ""))
end
C.BUILD = flat

sec("E3b stairs of 1-tile steps, 1 and 4 tiles deep: random search of hop patterns (hold right r ticks after each hop, jump on landing or at X before a face)")
for _, dd in ipairs({1, 4}) do
  local faces = {}
  C.BUILD = function() flat(); for s = 0, 3 do local c = 18 + s * dd; C.box(c, 8 - s, 32, 8, true); faces[s + 1] = C.tx(c) end end
  local GOAL = faces[4] + 24
  local best, bp, nok = 1e9, nil, 0
  for trial = 1, 300 do
    local prm = { X = math.random(0, 50), r = math.random(2, 40), buf = math.random() < 0.5, nr = math.random(0, 12) }
    C.setup{ x = 560, y = C.FLOOR, sword = false }
    local hopt = -100
    local r = C.trace(320, function(t, p)
      local nf; for _, f in ipairs(faces) do if f > p.x + 0.01 then nf = f; break end end
      local airt = t - hopt
      local dir = "right"
      if hopt > 0 and airt > prm.r and airt <= prm.r + prm.nr then dir = "" end
      if p.col % 2 == 1 and nf and nf - p.x <= prm.X then hopt = t; return C.btn(dir, "jump") end
      if prm.buf and p.col % 2 == 0 and nf and t % 2 == 0 then return C.btn(dir, "jump") end
      return dir end, function(t, p) return p.x >= GOAL and p.col % 2 == 1 end)
    local fin = r[#r]
    if fin.x >= GOAL and fin.y < C.FLOOR - 63 then nok = nok + 1; if #r < best then best = #r; bp = prm end end
  end
  -- reference: flat run to GOAL
  C.BUILD = flat; C.setup{ x = 560, y = C.FLOOR, sword = false }
  local rf = C.trace(320, function() return "right" end)
  note(("depth %d: %d/300 ok, best %s ticks (X%s r%s nr%s buf %s); flat run to x %d: %s"):format(dd, nok, best < 1e9 and best or "-", bp and bp.X or "-", bp and bp.r or "-", bp and bp.nr or "-", bp and tostring(bp.buf) or "-", GOAL, tostring((C.run_to(rf, GOAL)))))
end
end
