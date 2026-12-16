-- s2_f: the other player as terrain (ENV=flat). Opponent at x 840, performer from 600 (or as stated)
return function(lab)
local C = lab.include("common"); C.init(lab)
local P, note, sec, f2, f3 = C.P, lab.note, lab.section, C.f2, C.f3
local function flat() C.box(0, 2, 32, 11, false); C.box(0, 9, 32, 11, true) end
C.BUILD = flat
local OX = 840
-- opponent kinds: name, sword, facing, input source, killfirst
local OPP = {
  { "unarmed_face", false, -1, nil },
  { "unarmed_away", false, 1, nil },
  { "unarmed_duck", false, -1, function(t) return t == 1 and "down+jump" or "down" end },
  { "armed_mid", true, -1, nil },
  { "armed_high", true, -1, "up" },
  { "armed_low", true, -1, "down" },
  { "armed_away", true, 1, nil },
  { "corpse", false, -1, nil, true },
}
local function setup_opp(o, sw, px)
  C.setup{ x = px or 600, y = C.FLOOR, sword = sw, opp = { x = OX, y = C.FLOOR, facing = o[3], sword = o[2] } }
  C.rec_o = true
  if o[5] then lab.kill(C.O); lab.run(30, nil, nil, { log = false }) end
end
local function outcome(r)
  local d = C.died(r)
  local od = C.first(r, function(p) return p.o and (p.o.dead or p.o.st == "dead") end)
  local mx = select(2, C.minmax(r, "x"))
  local fin = r[#r]
  local oxf = fin.o and fin.o.x or 0
  local bounce = C.first(r, function(p, t) return t > 1 and r[t-1] and r[t-1].vy > 0.5 and p.vy < -1 and p.col % 2 == 0 end)
  return ("%s%s x%.0f(max %.0f) opp_dx %.1f%s"):format(d and ("DIED@" .. d .. " ") or "", (od and not d) and ("KILL@" .. od .. " ") or "", fin.x, mx, oxf - OX, bounce and (" BOUNCE@" .. bounce) or "")
end

sec("F1 runner (hold right 120 t from x 600) vs a body at 840")
for _, sw in ipairs({false, true}) do
  for _, o in ipairs(OPP) do
    setup_opp(o, sw)
    local r = C.trace(140, function() return "right" end, nil, o[4])
    local t900 = C.run_to(r, 900)
    note(("%s runner vs %s: %s ; x900 at t%s"):format(sw and "armed" or "unarmed", o[1], outcome(r), tostring(t900)))
  end
end

sec("F2 running jump over a body: jump when the feet are X px before the opponent (full run), hold right")
for _, sw in ipairs({false, true}) do
  for _, o in ipairs(OPP) do
    local out = {}
    for X = 8, 88, 8 do
      setup_opp(o, sw, 560)
      local jt
      local r = C.trace(220, function(t, p) if not jt and p.x >= OX - X then jt = t; return "right+jump" end; return "right" end, nil, o[4])
      local d = C.died(r); local fin = r[#r]
      local od = C.first(r, function(p) return p.o and (p.o.dead or p.o.st == "dead") end)
      local bounce = C.first(r, function(p, t) return t > 1 and r[t-1] and r[t-1].vy > 0.5 and p.vy < -1 and p.col % 2 == 0 end)
      local c = d and "D" or ((fin.x > OX + 16) and (bounce and "B" or "c") or "x")
      if od and not d then c = c .. "k" end
      out[#out+1] = ("X%d:%s"):format(X, c)
    end
    note(("%s jumper vs %s: %s"):format(sw and "armed" or "unarmed", o[1], table.concat(out, " ")))
  end
end
note("legend: c cleared (ends past the body), B cleared with a head bounce, x stopped short / blocked, D jumper died, k opponent died")

sec("F3 slider (slide pressed when X px before the body) vs bodies")
for _, sw in ipairs({false}) do
  for _, o in ipairs(OPP) do
    local out = {}
    for _, X in ipairs({20, 40, 60}) do
      setup_opp(o, sw, 560)
      local ts
      local r = C.trace(140, function(t, p) if not ts and p.x >= OX - X then ts = t; return "right+down+jump" end; if ts then return "right+down" end; return "right" end, nil, o[4])
      out[#out+1] = ("X%d: %s"):format(X, outcome(r))
    end
    note(("slider vs %s: %s"):format(o[1], table.concat(out, " | ")))
  end
end

sec("F4 pushing: performer starts touching (dx 10) and holds toward 90 t; opponent idle")
for _, sw in ipairs({false, true}) do
  for _, o in ipairs({ OPP[1], OPP[2], OPP[3], OPP[4], OPP[7] }) do
    C.setup{ x = OX - 10, y = C.FLOOR, sword = sw, opp = { x = OX, y = C.FLOOR, facing = o[3], sword = o[2] } }
    local r = C.trace(90, function() return "right" end, nil, o[4])
    local fin = r[#r]
    note(("%s pusher vs %s: pusher x %.1f -> %.1f, opp x %.1f -> %.1f, states %s / %s %s"):format(sw and "armed" or "unarmed", o[1], OX - 10, fin.x, OX, fin.o.x, fin.st, fin.o.st, outcome(r)))
  end
end

sec("F5 head bounce as a double jump: running jump onto a standing unarmed body (facing away) at X, hold right; landing x vs plain")
for _, oface in ipairs({1, -1}) do
  local out = {}
  for X = 24, 72, 4 do
    C.setup{ x = 560, y = C.FLOOR, sword = false, opp = { x = OX, y = C.FLOOR, facing = oface, sword = false } }
    local jt
    local r = C.trace(260, function(t, p) if not jt and p.x >= OX - X then jt = t; return "right+jump" end; return "right" end)
    local bounce = C.first(r, function(p, t) return t > 1 and r[t-1].vy > 0.5 and p.vy < -1 and p.col % 2 == 0 end)
    local ld = C.land(r, jt)
    local mn = C.minmax(r, "y", jt)
    out[#out+1] = ("X%d:%s%s"):format(X, ld and ("%.0f/%dt"):format(r[ld].x - r[jt].x, ld - jt) or "-", bounce and ("B(apex %.0f)"):format(C.FLOOR - mn) or "")
  end
  note(("opp facing %d: %s"):format(oface, table.concat(out, " ")))
end
end
