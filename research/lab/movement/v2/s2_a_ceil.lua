-- s2_a: ceilings and bonks (ENV=flat, tile edits)
return function(lab)
local C = lab.include("common"); C.init(lab)
local P, note, sec, f2, f3 = C.P, lab.note, lab.section, C.f2, C.f3

local function base(extra) return function() C.box(0, 2, 32, 11, false); C.box(0, 9, 32, 11, true); if extra then extra() end end end

-- A1 bonk response: slab row 5 (underside y=96) across the room; placed in air below it
sec("A1 bonk response vs vy and vx at contact")
do
  C.BUILD = base(function() C.box(0, 5, 32, 5, true) end)
  local out = {}
  for _, vx in ipairs({0.5, 1.0, 1.3, 1.7, 2.5, -1.3}) do
    C.setup{ x = 700, y = 99, vx = vx, vy = -2.6, settle = 0 }
    local r = C.trace(6, function() return "" end)
    local tc = C.first(r, function(p) return p.col % 4 >= 2 end)
    out[#out+1] = ("vx%.2f: %.3f>%.3f>%.3f"):format(vx, r[tc-1] and r[tc-1].vx or vx, r[tc].vx, r[tc+1].vx)
  end
  note("no direction held, bonk vx before>at>after: " .. table.concat(out, " "))
end
if false then
C.BUILD = base(function() C.box(0, 5, 32, 5, true) end)
for _, sw in ipairs({false, true}) do
  for _, v0 in ipairs({-2.6, -2.0, -1.2, -0.6, -0.3}) do
    local out = {}
    for _, vx in ipairs({0, 1.3, 2.5}) do
      for _, d in ipairs({3, 12}) do
        C.setup{ x = 700, y = 96 + d, vx = vx, vy = v0, sword = sw, settle = 0 }
        local r = C.trace(40, function() return vx > 0 and "right" or "" end)
        local tc = C.first(r, function(p) return p.col % 4 >= 2 end)
        if tc then
          local b = r[tc - 1] or r.start
          out[#out+1] = ("vx%.1f d%d: t%d y%.2f vy %.2f>%.2f>%.2f vx %.2f>%.2f>%.2f"):format(vx, d, tc, r[tc].y, b.vy, r[tc].vy, r[tc+1].vy, b.vx, r[tc].vx, r[tc+1].vx)
        else out[#out+1] = ("vx%.1f d%d: no contact miny %.2f"):format(vx, d, select(1, C.minmax(r, "y"))) end
      end
    end
    note((sw and "armed" or "unarmed") .. " v0=" .. v0 .. " | " .. table.concat(out, " | "))
  end
end

end
-- A2 jumps under a 1-tile ceiling (roof row 7, underside y=128, clearance 16) and 2 tiles (row 6)
for _, roof in ipairs({7, 6}) do
  sec("A2 jumps under roof row " .. roof .. " (clearance " .. (9 - roof) * 16 .. ")")
  C.BUILD = base(function() C.box(0, roof, 32, roof, true) end)
  for _, sw in ipairs({false, true}) do
    for _, mode in ipairs({"neutral", "standdir", "run6", "run10", "run20", "run40", "run40release"}) do
      local nrun = tonumber(mode:match("run(%d+)")) or 0
      C.setup{ x = 600, y = C.FLOOR, sword = sw }
      local x0
      local r = C.trace(nrun + 60, function(t)
        if t <= nrun then return "right" end
        if t == nrun + 1 then return mode == "neutral" and "jump" or (mode == "run40release" and "jump" or "right+jump") end
        if mode == "neutral" or mode == "run40release" then return "" end
        return "right" end)
      local lt = C.leave(r, nrun + 1); local ld = C.land(r, nrun + 1)
      local tc = C.first(r, function(p) return p.col % 4 >= 2 end)
      local miny = C.minmax(r, "y", nrun + 1)
      local b = r[nrun] or r.start
      note(("%s %s: air %s (leave t%s land t%s) dist %.2f apex %.2f bonk %s vx at bonk %s>%s vy %s>%s"):format(sw and "armed" or "unarmed", mode,
        tostring(ld and lt and ld - lt), tostring(lt), tostring(ld), ld and (r[ld].x - b.x) or -1, C.FLOOR - miny,
        tostring(tc and (tc - lt + 1)), tc and f2(r[tc-1].vx) or "-", tc and f2(r[tc].vx) or "-", tc and f2(r[tc-1].vy) or "-", tc and f2(r[tc].vy) or "-"))
    end
  end
end

-- A3 hop chains: ticks to cover D px with a flying start (40 run ticks first)
sec("A3 hop chains vs run, flying start")
local function chain(roof, mode, sw)
  C.BUILD = base(roof and function() C.box(0, roof, 32, roof, true) end or nil)
  C.setup{ x = 540, y = C.FLOOR, sword = sw }
  local r = C.trace(40 + 260, function(t, p)
    if t <= 40 or mode == "run" then return "right" end
    if mode == "hop" then return (t % 2 == 0) and "right+jump" or "right" end
    return "right" end)
  local x0 = r[40].x
  local got = {}
  for t = 41, #r do local d = r[t].x - x0; for _, D in ipairs({100, 200, 300, 400}) do if not got[D] and d >= D then got[D] = t - 40 end end end
  return ("100:%s 200:%s 300:%s 400:%s"):format(tostring(got[100]), tostring(got[200]), tostring(got[300]), tostring(got[400]))
end
for _, sw in ipairs({false, true}) do
  note((sw and "armed" or "unarmed") .. " run: " .. chain(nil, "run", sw))
  note((sw and "armed" or "unarmed") .. " hops open: " .. chain(nil, "hop", sw))
  note((sw and "armed" or "unarmed") .. " hops under 1-tile ceiling: " .. chain(7, "hop", sw))
  note((sw and "armed" or "unarmed") .. " run under 1-tile ceiling: " .. chain(7, "run", sw))
end

-- A4 tunnel 1 tile high (roof rows 2..7, cols 20..27 = x 848..976): run, slide, duck, crawl inside
sec("A4 inside a 1-tile tunnel")
local TUN = function() C.box(20, 2, 27, 7, true) end
for _, sw in ipairs({false, true}) do
  for _, tun in ipairs({false, true}) do
    C.BUILD = base(tun and TUN or nil)
    C.setup{ x = 560, sword = sw }
    local r = C.trace(260, function() return "right" end)
    local t1 = C.run_to(r, 848); local t2 = C.run_to(r, 976)
    note(("%s tunnel=%s run: x848 t%s x976 t%s vx inside %.3f states %s"):format(sw and "armed" or "unarmed", tostring(tun), tostring(t1), tostring(t2), t1 and r[t1+20].vx or 0, t1 and r[t1+20].st or "-"))
    -- slide entering the tunnel: slide pressed at x ~ 800
    C.setup{ x = 560, sword = sw }
    local ts
    local r2 = C.trace(200, function(t, p) if p.x < 800 then return "right" end; if not ts then ts = t; return "right+down+jump" end; return "right+down" end)
    local stop = C.first(r2, function(p, t) return t > (ts or 999) + 2 and math.abs(p.vx) < 0.05 end)
    note(("   slide from x800: stops at x%.1f t%s (slide length %.1f); state at stop %s"):format(stop and r2[stop].x or -1, tostring(stop and stop - ts), stop and r2[stop].x - r2[ts].x or -1, stop and r2[stop].st or "-"))
    -- crawl: continue holding down+right 120 more ticks
    local r3 = C.trace(120, function() return "down+right" end)
    note(("   crawl 120 t after: dx %.2f state %s"):format(r3[120].x - r3[1].x, r3[120].st))
    -- duck in tunnel from stance + jump while ducked + jump in tunnel standing
    C.setup{ x = 900, y = C.FLOOR, sword = sw }
    local r4 = C.trace(40, function(t) return t == 1 and "down+jump" or (t < 30 and "down" or "") end)
    local r5 = C.trace(50, function(t) return t == 1 and "jump" or "" end)
    local ld = C.land(r5)
    note(("   duck at x900: state t2 %s t20 %s ; standing jump inside: land t%s apex %.2f"):format(r4[2].st, r4[20].st, tostring(ld), C.FLOOR - select(1, C.minmax(r5, "y"))))
  end
end

-- A5 running jump at the tunnel ENTRY mouth (x 848): jump pressed when the feet reach X
sec("A5 jump at the entry mouth (full run, tunnel x 848..976)")
C.BUILD = base(TUN)
for _, sw in ipairs({false, true}) do
  local out = {}
  for X = 776, 856, 4 do
    C.setup{ x = 560, sword = sw }
    local jt
    local r = C.trace(200, function(t, p) if not jt and p.x >= X then jt = t; return "right+jump" end; return "right" end)
    local ld = C.land(r, jt)
    local t976 = C.run_to(r, 980)
    local maxc = 0; for t = jt, math.min(#r, jt + 40) do if r[t].col >= 4 then maxc = r[t].col end end
    out[#out+1] = ("X%d:%s"):format(X, ld and (("L%d@%.0f%s/t980:%s"):format(ld - jt, r[ld].x, maxc >= 4 and "/wall" or "", tostring(t976))) or ("noland:x%.0f,y%.0f,%s,c%02x"):format(r[#r].x, r[#r].y, r[#r].st, r[#r].col))
    if X == 816 and not sw then C.dump(r, jt, jt + 40, "dbg816 ") end
  end
  note((sw and "armed " or "unarmed ") .. table.concat(out, " "))
end
-- A6 running jump at the EXIT mouth (x 976) from inside
sec("A6 jump at the exit mouth (running inside, start 860)")
for _, sw in ipairs({false, true}) do
  local out = {}
  for X = 900, 984, 4 do
    C.setup{ x = 560, sword = sw }
    local jt
    local r = C.trace(200, function(t, p) if not jt and p.x >= X then jt = t; return "right+jump" end; return "right" end)
    local ld = C.land(r, jt)
    local t1040 = C.run_to(r, 1040)
    out[#out+1] = ("X%d:%s"):format(X, ld and (("L%d@%.0f/t1040:%s"):format(ld - jt, r[ld].x, tostring(t1040))) or ("noland:x%.0f,y%.0f,%s,c%02x"):format(r[#r].x, r[#r].y, r[#r].st, r[#r].col))
  end
  note((sw and "armed " or "unarmed ") .. table.concat(out, " "))
  C.setup{ x = 560, sword = sw }
  local r = C.trace(200, function() return "right" end)
  note("   no jump t1040: " .. tostring((C.run_to(r, 1040))))
end
end
