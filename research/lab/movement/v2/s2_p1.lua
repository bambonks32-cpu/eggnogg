-- s2_p1: player-1 repeats of key s2 results, and being knocked off a ledge by an air kick
return function(lab)
local C = lab.include("common"); C.init(lab)
local note, sec = lab.note, lab.section
local function flat() C.box(0, 2, 32, 11, false); C.box(0, 9, 32, 11, true) end
for _, who in ipairs({0, 1}) do
  sec("player " .. who)
  -- coyote after a full run off a bottomless edge
  C.BUILD = function() flat(); C.box(16, 9, 32, 11, false) end
  local s = {}
  for k = 0, 7 do
    C.setup{ x = 600, y = C.FLOOR, sword = false, who = who }
    local lv
    local r = C.trace(130, function(t, p) if not lv and p.col % 2 == 0 then lv = t end; if lv and t == lv + k then return "right+jump" end; return "right" end)
    local c = "-"; for t = lv + k, math.min(#r, lv + k + 2) do if r[t].vy < -1 then c = "C" end end
    s[#s+1] = c
  end
  note("coyote k0..7: " .. table.concat(s))
  -- ceiling bonk
  C.BUILD = function() flat(); C.box(0, 7, 32, 7, true) end
  C.setup{ x = 700, y = C.FLOOR, sword = false, who = who }
  local r = C.trace(40, function(t) return t == 1 and "right+jump" or "right" end)
  local tc = C.first(r, function(p) return p.col % 4 >= 2 end)
  note(("bonk t%s vx %.3f > %.3f, land t%s"):format(tostring(tc), r[tc-1].vx, r[tc].vx, tostring(C.land(r))))
  -- kick dive
  C.BUILD = function() flat(); C.box(12, 3, 16, 3, true) end
  for _, kick in ipairs({false, true}) do
    C.setup{ x = 790, y = 47.85, sword = false, who = who }
    local lv
    local r2 = C.trace(120, function(t, p) if not lv and p.col % 2 == 0 then lv = t end; if lv and kick and t == lv then return "attack" end; return lv and "" or "right" end,
      function(t, p) return lv and t > lv and p.col % 2 == 1 end)
    note(("drop 6 tiles kick=%s: lands t%d"):format(tostring(kick), #r2))
  end
  -- far wall pit 5
  C.BUILD = function() flat(); C.box(20, 9, 24, 11, false) end
  C.setup{ x = 600, y = C.FLOOR, sword = false, who = who }
  local lv, jt
  local r3 = C.trace(300, function(t, p) if not lv and p.col % 2 == 0 then lv = t end
    if not jt then if lv and t == lv + 2 then jt = t; return "right+jump" end; return "right" end
    return (t % 2 == 0) and "right+jump" or "right" end, function(t, p) return (p.col % 2 == 1 and t > 5 and p.x > 848) or p.dead or p.y > 200 end)
  note(("pit5: end t%d x %.1f y %.1f dead %s"):format(#r3, r3[#r3].x, r3[#r3].y, tostring(r3[#r3].dead)))
  -- fleche leap
  C.BUILD = function() C.box(0, 2, 32, 11, false); C.box(0, 10, 32, 11, true); C.box(0, 9, 15, 9, true) end
  C.setup{ x = 560, y = C.FLOOR, sword = true, who = who }
  local pt
  local r4 = C.trace(300, function(t, p) if not pt and p.x >= 772 then pt = t; return "right+attack" end; return "right" end)
  local lv4 = C.leave(r4); local ld4 = C.land(r4, lv4)
  note(("fleche leap lands %.1f px out"):format(r4[ld4].x - 784))
end

sec("knocked off a 3-tile ledge by an air kick (performer idle at 776 facing left; opponent jumps from 730 and kicks at air tick q); performer mashes jump from the hit")
local function ledge() C.box(0, 2, 32, 11, false); C.box(0, 11, 32, 11, true); C.box(0, 8, 15, 11, true) end
C.BUILD = ledge
for _, q in ipairs({6, 10, 14, 18, 22}) do
  C.setup{ x = 776, y = 127.85, sword = false, facing = -1, opp = { x = 724, y = 127.85, facing = 1, sword = false } }
  C.rec_o = true
  local hit
  local r = C.trace(150, function(t, p) if not hit and p.hp < 100 then hit = t end; if hit and t % 2 == 0 then return "left+jump" end; return "" end, nil,
    function(t) if t == 1 then return "right+jump" end; if t == 1 + q then return "right+attack" end; return "right" end)
  local lv = C.leave(r)
  local seq, last = {}, nil
  for t = (hit or 1), math.min(#r, (hit or 1) + 40) do local st = r[t].st .. (r[t].col % 2 == 0 and "*" or ""); if st ~= last then seq[#seq+1] = (t - (hit or 0)) .. ":" .. st; last = st end end
  local fin = r[#r]
  note(("q%d: hit t%s hp %d, leave t%s; states after hit %s; end x %.1f y %.1f (top 127.85)"):format(q, tostring(hit), fin.hp, tostring(lv), table.concat(seq, " "), fin.x, fin.y))
end
end
