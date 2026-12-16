-- s2_b: falls 1..10 tiles, drift, fast fall, landing lag, buffers (ENV=flat, tile edits)
return function(lab)
local SKIPB1 = true
local C = lab.include("common"); C.init(lab)
local P, note, sec, f2, f3 = C.P, lab.note, lab.section, C.f2, C.f3
local EDGE = 784           -- ledge = cols 0..15 (x < 784)
local FL = 16 * 11 - 0.15  -- low floor (row 11) feet y
local function geo(h) return function()
  C.box(0, 1, 32, 11, false); C.box(0, 0, 32, 0, true); C.box(0, 11, 32, 11, true)
  C.box(0, 11 - h, 15, 11, true) end end
local function top(h) return 16 * (11 - h) - 0.15 end

sec("B1 fall time and landing speed (drop from rest at the edge), and drift tables")
for h = 1, (SKIPB1 and 0 or 10) do
  C.BUILD = geo(h)
  -- drop from rest
  C.setup{ x = EDGE + 0.5, y = top(h), sword = false, settle = 0 }
  local r = C.trace(120, function() return "" end)
  local ld = C.land(r)
  local lt = C.leave(r) or 1
  local vyl = ld and r[ld - 1].vy or 0
  local maxvy = select(2, C.minmax(r, "vy", 1, ld or #r))
  -- full run off, holding right
  local res = {}
  for _, m in ipairs({"toward", "letgo0", "letgo8", "letgo16", "away0", "away8", "away16", "walk"}) do
    C.setup{ x = (m == "walk") and (EDGE - 4) or 600, y = top(h), sword = false }
    local leave
    local rr = C.trace(260, function(t, p)
      if m == "walk" then return "right" end
      if not leave and p.col % 2 == 0 then leave = t end
      if not leave then return "right" end
      local k = t - leave
      if m == "toward" then return "right" end
      local K = tonumber(m:match("%d+"))
      if m:find("letgo") then return k < K and "right" or "" end
      return k < K and "right" or "left" end)
    local lv = C.leave(rr); local ldd = C.land(rr, lv)
    res[#res+1] = ("%s %s"):format(m, ldd and ("%.1f/%dt"):format(rr[ldd].x - rr[math.max(1,lv - 1)].x, ldd - lv + 1) or ("nl:x%.0f,y%.0f,%s"):format(rr[#rr].x, rr[#rr].y, rr[#rr].st))
  end
  note(("h%d (%d px): drop t%s vy_land %.2f max %.2f | drift from leave point: %s"):format(h, h * 16, tostring(ld and (ld - lt + 1)), vyl, maxvy, table.concat(res, " ")))
end

sec("B2 fast fall attempts, drop from rest at the edge, h=10 and h=4")
for _, h in ipairs({4, 10}) do
  C.BUILD = geo(h)
  for _, m in ipairs({"none", "down", "kick1", "kick10", "armed_tap1", "armed_hold", "downjump1", "up"}) do
    local sw = m:find("armed") ~= nil
    C.setup{ x = EDGE + 0.5, y = top(h), sword = sw, settle = 0 }
    local r = C.trace(200, function(t)
      if m == "down" then return "down" end
      if m == "up" then return "up" end
      if m == "kick1" then return t == 2 and "attack" or "" end
      if m == "kick10" then return t == 10 and "attack" or "" end
      if m == "armed_tap1" then return t == 2 and "attack" or "" end
      if m == "armed_hold" then return t >= 2 and t < 40 and "attack" or "" end
      if m == "downjump1" then return t == 2 and "down+jump" or (t > 2 and "down" or "") end
      return "" end)
    local ld = C.land(r)
    local mx = select(2, C.minmax(r, "vy", 1, ld or #r))
    local after = {}
    if ld then for k = 0, 6 do after[#after+1] = r[ld + k].st end end
    note(("h%d %s: land t%s vy_land %.2f maxvy %.2f dead %s states from landing %s"):format(h, m, tostring(ld), ld and r[ld-1].vy or 0, mx, tostring((C.died(r))), table.concat(after, ",")))
  end
end

sec("B3 landing lag: hold right from the landing tick (drop from rest), ticks to +16/+32 px; jump on landing tick")
for _, h in ipairs({1, 4, 10}) do
  C.BUILD = geo(h)
  for _, sw in ipairs({false, true}) do
    C.setup{ x = EDGE + 0.5, y = top(h), sword = sw, settle = 0 }
    local ld
    local r = C.trace(200, function(t, p) if not ld and p.col % 2 == 1 and t > 2 then ld = t end; if ld then return "right" end; return "" end)
    local x0 = r[ld].x
    local a = C.first(r, function(p, t) return t > ld and p.x - x0 >= 16 end)
    local b = C.first(r, function(p, t) return t > ld and p.x - x0 >= 32 end)
    C.setup{ x = EDGE + 0.5, y = top(h), sword = sw, settle = 0 }
    local ld2
    local r2 = C.trace(200, function(t, p) if not ld2 and p.col % 2 == 1 and t > 2 then ld2 = t; return "jump" end; return "" end)
    local up = C.first(r2, function(p, t) return t > ld2 and p.vy < -1 end)
    note(("h%d %s: landed t%d states %s,%s,%s; +16 px after %d t, +32 after %d t; jump on landing tick rises at +%s"):format(h, sw and "armed" or "unarmed", ld, r[ld].st, r[ld+1].st, r[ld+2].st, a - ld, b - ld, tostring(up and up - ld2)))
  end
end
-- flat reference: from standstill on the floor
do C.BUILD = geo(1); C.setup{ x = 900, y = FL, sword = false }
  local r = C.trace(40, function() return "right" end)
  note(("flat standstill: +16 after %d t, +32 after %d t"):format(C.first(r, function(p) return p.x - 900 >= 16 end), C.first(r, function(p) return p.x - 900 >= 32 end)))
end

sec("B4 buffers across a landing (drop from rest, h=3): input k ticks before landing (k<0 = after)")
C.BUILD = geo(3)
C.setup{ x = EDGE + 0.5, y = top(3), sword = false, settle = 0 }
local ref = C.trace(80, function() return "" end)
local LT = C.land(ref)
note("reference landing tick " .. LT)
for _, sw in ipairs({false, true}) do
  for _, m in ipairs({"dj", "rdj", "j", "a", "da", "rj"}) do
    local out = {}
    for k = 12, -4, -1 do
      C.setup{ x = EDGE + 0.5, y = top(3), sword = sw, settle = 0 }
      local pt = LT - k
      local r = C.trace(LT + 40, function(t)
        local held = (m == "rdj" or m == "rj") and "right" or ""
        if m == "dj" or m == "da" or m == "rdj" then held = held .. (held ~= "" and "+" or "") .. "down" end
        if t < pt - 1 then return "" end
        if t == pt then
          local p = (m == "dj" or m == "rdj" or m == "j" or m == "rj") and "jump" or "attack"
          return held ~= "" and (held .. "+" .. p) or p end
        return held end)
      -- outcome: state seen in first 8 ticks after landing (or in air before)
      local seen = {}
      local ld = C.land(r)
      local o = ""
      for t = math.max(1, pt), math.min(#r, LT + 10) do local s = r[t].st; if s ~= seen[#seen] then seen[#seen+1] = s end end
      out[#out+1] = ("k%d:%s"):format(k, table.concat(seen, ">"))
    end
    note((sw and "armed " or "unarmed ") .. m .. " | " .. table.concat(out, " "))
  end
end

sec("B5 run off a drop onto lower ground: ticks from x 600 to x 1000 (start standstill), vs flat")
for _, h in ipairs({0, 1, 2, 3, 5}) do
  C.BUILD = h > 0 and geo(h) or function() C.box(0, 1, 32, 11, false); C.box(0, 0, 32, 0, true); C.box(0, 11, 32, 11, true) end
  for _, sw in ipairs({false, true}) do
    C.setup{ x = 600, y = h > 0 and top(h) or FL, sword = sw }
    local r = C.trace(260, function() return "right" end)
    local lv = C.leave(r)
    local ld = lv and C.land(r, lv)
    note(("drop %d tiles %s: x1000 at t%s (air %s t, landing vx %s)"):format(h, sw and "armed" or "unarmed", tostring((C.run_to(r, 1000))), tostring(ld and ld - lv), ld and f2(r[ld].vx) or "-"))
  end
end
end
