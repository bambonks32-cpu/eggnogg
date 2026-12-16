-- s2_rooms: measure the room/drill designs (times = ticks from the first input tick to the goal)
return function(lab)
local C = lab.include("common"); C.init(lab)
local P, note, sec = C.P, lab.note, lab.section
local function flat() C.box(0, 2, 32, 11, false); C.box(0, 9, 32, 11, true) end
local function stats(list)
  table.sort(list)
  if #list == 0 then return "none" end
  return ("n=%d best %d, good(25%%) %d, median %d, relaxed(slowest) %d"):format(#list, list[1], list[math.max(1, math.floor(#list * 0.25))], list[math.ceil(#list / 2)], list[#list])
end

sec("R1 Far wall: pit cols 20-24 (x 848-928) rows 9-11, start 600; goal grounded x>928 on the surface")
C.BUILD = function() flat(); C.box(20, 9, 24, 11, false) end
do local ok, cells = {}, {}
  for _, mode in ipairs({"c0", "c1", "c2", "c3", "c4", "c5", "g0", "g4", "g8"}) do
    local s = {}
    for m = 0, 16, 2 do
      C.setup{ x = 600, y = C.FLOOR, sword = false }
      local lv, jt
      local r = C.trace(300, function(t, p)
        if not lv and p.col % 2 == 0 then lv = t end
        if not jt then local k = tonumber(mode:match("c(%d)")); local X = tonumber(mode:match("g(%d+)"))
          if k and lv and t == lv + k then jt = t; return "right+jump" end
          if X and p.x >= 848 - X then jt = t; return "right+jump" end
          return "right" end
        if t > jt + m and t % 2 == 0 then return "right+jump" end
        return "right" end, function(t, p) return (p.col % 2 == 1 and t > 5 and p.x > 848) or p.dead or p.y > 200 end)
      local fin = r[#r]
      local good = fin.col % 2 == 1 and fin.x > 928 and fin.y < 145 and not fin.dead
      if good then ok[#ok+1] = #r end
      s[#s+1] = good and tostring(#r) or "."
    end
    cells[#cells+1] = mode .. ":" .. table.concat(s, ",")
  end
  note(table.concat(cells, " "))
  note("R1 times: " .. stats(ok))
end

sec("R2 Pit escape: surface row 3, pit cols 20-21 (x 848-880) 8 deep; start 820 standing; goal grounded on the surface at x >= 888")
C.BUILD = function() C.box(0, 1, 32, 11, false); C.box(0, 0, 32, 0, true); C.box(0, 3, 32, 11, true); C.box(20, 3, 21, 10, false) end
do local ok, s = {}, {}
  for _, pol in ipairs({"far", "near"}) do
    for k = 0, 40, 2 do
      C.setup{ x = 820, y = 47.85, sword = false }
      local lv
      local r = C.trace(500, function(t, p)
        if not lv and p.col % 2 == 0 then lv = t end
        if not lv or t < lv + k then return "right" end
        local d = pol == "far" and "right" or "left"
        return (t % 2 == 0) and (d .. "+jump") or d end, function(t, p) return lv and t > lv + 2 and p.col % 2 == 1 and p.y < 48.5 end)
      local fin = r[#r]
      local good = fin.col % 2 == 1 and fin.y < 48.5 and fin.x >= 888
      if good then ok[#ok+1] = #r end
      s[#s+1] = pol .. k .. ":" .. (good and #r or (fin.y < 48.5 and "back" or "."))
    end
  end
  note(table.concat(s, " "))
  note("R2 times: " .. stats(ok))
end

sec("R3 Express elevator: platform cols 12-16 row 2 (top 31.85, edge x 800), floor row 9 (112 px below); start 790; goal grounded on the floor")
C.BUILD = function() flat(); C.box(12, 2, 16, 2, true) end
do local s, ok = {}, {}
  for _, k in ipairs({"none", 0, 1, 2, 5, 10, 15, 20, 25, 30, 35, 40}) do
    C.setup{ x = 790, y = 31.85, sword = false }
    local lv
    local r = C.trace(120, function(t, p) if not lv and p.col % 2 == 0 then lv = t end
      if lv and k ~= "none" and t == lv + k then return "attack" end
      return lv and "" or "right" end, function(t, p) return lv and t > lv and p.col % 2 == 1 end)
    s[#s+1] = tostring(k) .. ":" .. #r
    ok[#ok+1] = #r
  end
  note("kick at leave+k: " .. table.concat(s, " "))
end

sec("R4 Step sprint: four 1-tile steps 3 tiles deep (faces x 848, 896, 944, 992), start 560, goal x>=1040 on the top")
C.BUILD = function() flat(); for st = 0, 3 do C.box(20 + st * 3, 8 - st, 32, 8, true) end end
do local faces = {848, 896, 944, 992}; local ok, s = {}, {}
  for X = 0, 48, 2 do
    C.setup{ x = 560, y = C.FLOOR, sword = false }
    local r = C.trace(320, function(t, p)
      local nf; for _, f in ipairs(faces) do if f > p.x + 0.01 then nf = f; break end end
      if nf and nf - p.x <= X and p.col % 2 == 1 then return "right+jump" end
      return "right" end, function(t, p) return p.x >= 1040 and p.col % 2 == 1 end)
    local fin = r[#r]
    local good = fin.x >= 1040 and fin.y < C.FLOOR - 63
    if good then ok[#ok+1] = #r end
    s[#s+1] = ("X%d:%s"):format(X, good and #r or ".")
  end
  note(table.concat(s, " "))
  note("R4 times: " .. stats(ok))
  C.BUILD = flat; C.setup{ x = 560, y = C.FLOOR, sword = false }
  local rf = C.trace(260, function() return "right" end); note("flat reference to 1040: " .. tostring((C.run_to(rf, 1040))))
end

sec("R5 Low door: 1-tile hurdle col 17 (x 800-816), 1-tile tunnel cols 21-27 (mouth x 864); start 560; goal x >= 1000")
C.BUILD = function() flat(); C.box(17, 8, 17, 8, true); C.box(21, 2, 27, 7, true) end
do local ok, s = {}, {}
  for X = 0, 60, 2 do
    C.setup{ x = 560, y = C.FLOOR, sword = false }
    local jt
    local r = C.trace(300, function(t, p) if not jt and p.x >= 800 - X then jt = t; return "right+jump" end; return "right" end, function(t, p) return p.x >= 1000 end)
    local fin = r[#r]
    local good = fin.x >= 1000
    if good then ok[#ok+1] = #r end
    s[#s+1] = ("X%d:%s"):format(X, good and #r or (fin.col >= 4 and "cling" or "."))
  end
  note(table.concat(s, " "))
  note("R5 times: " .. stats(ok))
end

sec("R6 Shove: ledge cols 0-15 rows 6-8 (top 95.85, edge 784) over floor row 9; dummy unarmed at 774 facing left; start 700; release right after r ticks of contact; goal: dummy below the top and you on top")
C.BUILD = function() flat(); C.box(0, 6, 15, 8, true) end
do local ok, s = {}, {}
  for rel = 0, 30, 1 do
    C.setup{ x = 700, y = 95.85, sword = false, opp = { x = 774, y = 95.85, facing = -1, sword = false } }
    C.rec_o = true
    local ct
    local r = C.trace(160, function(t, p) if not ct and p.o and p.o.x - p.x < 14 then ct = t end; if ct and t >= ct + rel then return "" end; return "right" end,
      function(t, p) return p.o and p.o.y > 100 and p.col % 2 == 1 and math.abs(p.vx) < 0.05 end)
    local fin = r[#r]
    local good = fin.o.y > 100 and fin.y < 96.5 and fin.col % 2 == 1
    if good then ok[#ok+1] = #r end
    s[#s+1] = ("r%d:%s"):format(rel, good and #r or (fin.y > 96.5 and "fell" or "."))
  end
  note(table.concat(s, " "))
  note("R6 times: " .. stats(ok))
end

sec("R7 Two-tile step: step cols 20-32 rows 7-8 (face 848, top 111.85); start 560; goal x >= 1000 on top: sweep jump X and first wall-jump threshold v")
C.BUILD = function() flat(); C.box(20, 7, 32, 8, true) end
do local ok, cells = {}, {}
  for X = 0, 24, 2 do
    local s = {}
    for _, v in ipairs({-2.06, -1.5, -1.0, -0.5, 0, 0.5, 1.0}) do
      C.setup{ x = 560, y = C.FLOOR, sword = false }
      local jt, nwj = nil, 0
      local r = C.trace(300, function(t, p)
        if not jt then if p.x >= 848 - X then jt = t; return "right+jump" end; return "right" end
        if p.wj > nwj then nwj = p.wj end
        if nwj == 0 and 848 - p.x <= 6 and p.vy >= v then return "right+jump" end
        return "right" end, function(t, p) return p.x >= 1000 end)
      local fin = r[#r]
      local good = fin.x >= 1000 and fin.y < 112.5
      if good then ok[#ok+1] = #r end
      s[#s+1] = good and tostring(#r) or "."
    end
    cells[#cells+1] = ("X%d:%s"):format(X, table.concat(s, ","))
  end
  note("(v = -2.06,-1.5,-1,-0.5,0,0.5,1) " .. table.concat(cells, " "))
  note("R7 times: " .. stats(ok))
end

sec("R8 Hurdle the dummy: unarmed dummy at 840 facing left; start 560; goal x >= 900 grounded and the dummy moved < 2 px")
C.BUILD = flat
do local ok, s = {}, {}
  for X = 0, 72, 4 do
    C.setup{ x = 560, y = C.FLOOR, sword = false, opp = { x = 840, y = C.FLOOR, facing = -1, sword = false } }
    C.rec_o = true
    local jt
    local r = C.trace(220, function(t, p) if not jt and p.x >= 840 - X then jt = t; return "right+jump" end; return "right" end,
      function(t, p) return p.x >= 900 and p.col % 2 == 1 end)
    local fin = r[#r]
    local good = fin.x >= 900 and math.abs(fin.o.x - 840) < 2 and not fin.dead
    if good then ok[#ok+1] = #r end
    s[#s+1] = ("X%d:%s"):format(X, good and #r or (math.abs(fin.o.x - 840) >= 2 and "push" or "."))
  end
  note(table.concat(s, " "))
  note("R8 times: " .. stats(ok))
end

sec("R9 Look before you leap: ledge edge x 784 (cols 16-32 rows 9-11 empty = bottomless); start 600; goal: back on the ledge after being airborne past the edge")
C.BUILD = function() flat(); C.box(16, 9, 32, 11, false) end
do local ok, s = {}, {}
  for k = 0, 6 do
    for _, hold in ipairs({0, 4, 8, 16, 40}) do
      C.setup{ x = 600, y = C.FLOOR, sword = false }
      local lv
      local r = C.trace(220, function(t, p)
        if not lv and p.col % 2 == 0 then lv = t end
        if not lv or t < lv + k then return "right" end
        if t == lv + k then return "left+jump" end
        if t <= lv + k + hold then return "left" end
        return "" end, function(t, p) return (lv and t > lv + 1 and p.col % 2 == 1) or p.dead or p.y > 200 end)
      local fin = r[#r]
      local good = fin.col % 2 == 1 and fin.x < 784 and not fin.dead
      if good then ok[#ok+1] = #r end
      s[#s+1] = ("k%d/h%d:%s"):format(k, hold, good and #r or ".")
    end
  end
  note(table.concat(s, " "))
  note("R9 times: " .. stats(ok))
end
end
