-- s2_c: edges: coyote after every way of leaving, turn-back hang + ledge recovery, floating platform, B4 redo
return function(lab)
local C = lab.include("common"); C.init(lab)
local P, note, sec, f2, f3 = C.P, lab.note, lab.section, C.f2, C.f3
local EDGE = 784
local FL = 16 * 11 - 0.15
local function geo(h, extra) return function()
  C.box(0, 1, 32, 11, false); C.box(0, 0, 32, 0, true); C.box(0, 11, 32, 11, true)
  if h > 0 then C.box(0, 11 - h, 15, 11, true) end
  if extra then extra() end end end
local function top(h) return 16 * (11 - h) - 0.15 end

sec("B4 (redo, open air) buffers across a landing: drop from rest at x900 from 48 px; input k ticks before the landing tick")
C.BUILD = geo(0)
C.setup{ x = 900, y = FL - 48, sword = false, settle = 0 }
local ref = C.trace(80, function() return "" end)
local LT = C.land(ref)
note("reference landing tick " .. LT)
for _, sw in ipairs({false, true}) do
  for _, m in ipairs({"dj", "rdj", "j", "rj", "a", "ra"}) do
    local out = {}
    for k = 12, -3, -1 do
      C.setup{ x = 900, y = FL - 48, sword = sw, settle = 0 }
      local pt = LT - k
      local r = C.trace(LT + 40, function(t)
        local held = (m:sub(1, 1) == "r") and "right" or ""
        if m == "dj" or m == "rdj" then held = held .. (held ~= "" and "+" or "") .. "down" end
        if t < pt - 1 then return "" end
        if t == pt then local p = m:find("j") and "jump" or "attack"; return held ~= "" and (held .. "+" .. p) or p end
        return held end)
      local seen = {}
      for t = math.max(1, pt), math.min(#r, LT + 12) do local s = r[t].st; if r[t].vy < -1.5 and r[t].col % 2 == 0 and t > LT - 1 then s = "JUMP" end; if s ~= seen[#seen] then seen[#seen+1] = s end end
      out[#out+1] = ("k%d:%s"):format(k, table.concat(seen, ">"))
    end
    note((sw and "armed " or "unarmed ") .. m .. " | " .. table.concat(out, " "))
  end
end

-- C1 coyote after each way of leaving a 3-tile ledge (edge x 784, top y 127.85, floor below row 11)
sec("C1 coyote by way of leaving (h=3): C = coyote jump, W = wall jump, - = nothing; k = ticks after the leave tick")
local H = 3
C.BUILD = geo(H)
local ways = {
  { "run", false, function(t, p) return "right" end, 600 },
  { "run_armed", true, function(t, p) return "right" end, 600 },
  { "glide", false, function(t, p) return p.x < 760 and "right" or "" end, 600 },
  { "slide", false, function(t, p) if p.x < 730 then return "right" end; return (p.st == "run") and "right+down+jump" or "right+down" end, 600 },
  { "stab_lunge", true, function(t, p) if p.x < 768 then return "right" end; return "attack" end, 600 },
  { "fleche", true, function(t, p) if p.x < 740 then return "right" end; if p.x < 742.6 then return "right+attack" end; return "right" end, 600 },
  { "kick_run", false, function(t, p) if p.x < 768 then return "right" end; return "right+attack" end, 600 },
  { "backwards_glide", false, function(t, p) return "" end, 760, -1, 1.6 },
  { "walk_slow", false, function(t, p) return "right" end, 776 },
}
for _, w in ipairs(ways) do
  local name, sw, fn, sx, face, vx0 = w[1], w[2], w[3], w[4], w[5], w[6]
  -- find leave tick with a dry run
  C.setup{ x = sx, y = top(H), sword = sw, facing = face or 1, vx = vx0 }
  local pressed = {}
  local r = C.trace(220, function(t, p) return fn(t, p) end)
  local lv = C.leave(r)
  local out = {}
  if lv then
    for k = 0, 8 do
      C.setup{ x = sx, y = top(H), sword = sw, facing = face or 1, vx = vx0 }
      local r2 = C.trace(lv + 12, function(t, p) local b = fn(t, p); if t == lv + k and not b:find("jump") then b = (b ~= "" and (b .. "+") or "") .. "jump" end; return b end)
      local c = "-"
      for t = lv + k, math.min(#r2, lv + k + 2) do if r2[t].vy < -1.0 then c = (r2[t].wj > 0) and "W" or "C" end end
      out[#out+1] = c
    end
  end
  note(("%-16s leave t%s vx %.2f st %s | k0..8: %s"):format(name, tostring(lv), lv and r[lv].vx or 0, lv and r[lv].st or "-", table.concat(out, "")))
end
-- pushed off by a kick: opponent unarmed at 762 facing right kicks the performer standing at 778
sec("C1b pushed off the ledge by a kick, then jump mashed from k ticks after the kick lands")
for _, kk in ipairs({0, 5, 10, 15, 20, 25, 30}) do
  C.BUILD = geo(H)
  C.setup{ x = 776, y = top(H), sword = false, facing = -1, opp = { x = 756, y = top(H), facing = 1, sword = false } }
  local r = C.trace(90, function(t, p) if t > 3 + kk and t % 2 == 0 then return "jump" end; return "" end, nil, function(t) return t == 3 and "attack" or "" end)
  local hit = C.first(r, function(p) return p.hp < 100 end)
  local lv = C.leave(r)
  local j = C.first(r, function(p, t) return t > (lv or 1) and p.vy < -1 end)
  note(("kick: hp hit t%s leave t%s states %s..%s, first jump t%s (wj %s) final y %.1f st %s"):format(tostring(hit), tostring(lv), lv and r[lv].st or "-", lv and r[math.min(#r, lv + 6)].st or "-", tostring(j), j and r[j].wj or "-", r[#r].y, r[#r].st))
end

-- C2 turn back after running off: hold left from leave+k: hang depth; then ledge recovery policy (mash jump while holding toward the face, mash = every 2nd tick)
sec("C2 run off, turn back toward the ledge face at leave+k: hang? hang depth below the lip; recovery to the top with mashed jump")
for _, h in ipairs({2, 3, 4, 6, 8}) do
  C.BUILD = geo(h)
  for _, sw in ipairs({false, true}) do
    local hang, rec = {}, {}
    for k = 0, 24, 2 do
      C.setup{ x = 600, y = top(h), sword = sw }
      local lv
      local r = C.trace(220, function(t, p) if not lv and p.col % 2 == 0 then lv = t end; if not lv or t < lv + k then return "right" end; return "left" end)
      local hg = C.first(r, function(p, t) return lv and t > lv and p.col >= 8 and math.abs(p.vy) < 0.01 end)
      hang[#hang+1] = ("k%d:%s"):format(k, hg and ("%.1f"):format(r[hg].y - top(h)) or "-")
      -- recovery: hold left from leave+k, mash jump from leave+k
      C.setup{ x = 600, y = top(h), sword = sw }
      lv = nil
      local r2 = C.trace(260, function(t, p) if not lv and p.col % 2 == 0 then lv = t end; if not lv or t < lv + k then return "right" end; return (t % 2 == 0) and "left+jump" or "left" end)
      local ok = C.first(r2, function(p, t) return lv and t > lv + 2 and p.col % 2 == 1 and p.y < top(h) + 1 end)
      rec[#rec+1] = ("k%d:%s"):format(k, ok and tostring(ok - lv) or "-")
    end
    note(("h%d %s hang depth: %s"):format(h, sw and "armed" or "unarmed", table.concat(hang, " ")))
    note(("h%d %s recovered on top after (ticks from leave): %s"):format(h, sw and "armed" or "unarmed", table.concat(rec, " ")))
  end
end

-- C3 floating one-tile platform (col 16 row 6: x 784..800, top 95.85), floor row 11
sec("C3 floating 1-tile platform: walk off right from standstill at x 796, turn back at leave+k, mash jump")
C.BUILD = function() C.box(0, 1, 32, 11, false); C.box(0, 0, 32, 0, true); C.box(0, 11, 32, 11, true); C.box(16, 6, 16, 6, true) end
for _, sw in ipairs({false, true}) do
  local out, hang = {}, {}
  for k = 0, 20, 2 do
    C.setup{ x = 796, y = 95.85, sword = sw }
    local lv
    local r = C.trace(200, function(t, p) if not lv and p.col % 2 == 0 then lv = t end; if not lv or t < lv + k then return "right" end; return "left" end)
    local hg = C.first(r, function(p, t) return lv and t > lv and p.col >= 8 and math.abs(p.vy) < 0.01 end)
    hang[#hang+1] = ("k%d:%s"):format(k, hg and ("%.1f"):format(r[hg].y - 95.85) or "-")
    C.setup{ x = 796, y = 95.85, sword = sw }
    lv = nil
    local r2 = C.trace(260, function(t, p) if not lv and p.col % 2 == 0 then lv = t end; if not lv or t < lv + k then return "right" end; return (t % 2 == 0) and "left+jump" or "left" end)
    local ok = C.first(r2, function(p, t) return lv and t > lv + 2 and p.col % 2 == 1 and p.y < 96.5 end)
    out[#out+1] = ("k%d:%s"):format(k, ok and tostring(ok - lv) or "-")
  end
  note((sw and "armed" or "unarmed") .. " leave at walk speed. hang depth: " .. table.concat(hang, " "))
  note((sw and "armed" or "unarmed") .. " back on top after: " .. table.concat(out, " "))
  -- from a full run onto and off the platform? place in air above it: land then run off
end

-- C4 dropping onto a lower floor without losing time: ticks to x 1000 from standstill at 600, by strategy
sec("C4 down a drop of h tiles: run off vs jump at the edge (press X px before) vs slide off; ticks to x 1000")
for _, h in ipairs({1, 2, 3}) do
  C.BUILD = geo(h)
  local out = {}
  for _, s in ipairs({"runoff", "j0", "j8", "j16", "j24", "j32", "coyote3", "slide40", "slide20"}) do
    C.setup{ x = 600, y = top(h), sword = false }
    local done = false
    local r = C.trace(260, function(t, p)
      if s == "runoff" then return "right" end
      local X = tonumber(s:match("j(%d+)"))
      if X then if not done and p.x >= EDGE - X then done = true; return "right+jump" end; return "right" end
      if s == "coyote3" then if not done and p.col % 2 == 0 then done = t end; if done and t == done + 3 then return "right+jump" end; return "right" end
      local S = tonumber(s:match("slide(%d+)"))
      if not done and p.x >= EDGE - S then done = true; return "right+down+jump" end
      if done and p.col % 2 == 1 and p.st ~= "run" then return "right+down" end
      return "right" end)
    out[#out+1] = s .. ":" .. tostring((C.run_to(r, 1000)))
  end
  note(("h%d: %s"):format(h, table.concat(out, " ")))
end
end
