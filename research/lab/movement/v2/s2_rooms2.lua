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

sec("R2 Pit escape: surface row 3, pit cols 20-21 (x 848-880) 8 deep; start 820 standing; goal grounded on the surface either side (F far, N near)")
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
      local good = fin.col % 2 == 1 and fin.y < 48.5
      if good then ok[#ok+1] = #r end
      s[#s+1] = pol .. k .. ":" .. (good and (#r .. (fin.x >= 888 and "F" or "N")) or ".")
    end
  end
  note(table.concat(s, " "))
  note("R2 times: " .. stats(ok))
end

sec("R3 Express elevator: platform cols 12-16 row 3 (top 47.85, edge x 800), floor row 9 (96 px below); start 790; goal grounded on the floor")
C.BUILD = function() flat(); C.box(12, 3, 16, 3, true) end
do local s, ok = {}, {}
  for _, k in ipairs({"none", 0, 1, 2, 5, 10, 15, 20, 25, 30, 35, 40}) do
    C.setup{ x = 790, y = 47.85, sword = false }
    local lv
    local r = C.trace(120, function(t, p) if not lv and p.col % 2 == 0 then lv = t end
      if lv and k ~= "none" and t == lv + k then return "attack" end
      return lv and "" or "right" end, function(t, p) return lv and t > lv and p.col % 2 == 1 end)
    s[#s+1] = tostring(k) .. ":" .. #r
    ok[#ok+1] = #r
  end
  note("kick at leave+k: " .. table.concat(s, " "))
end

end
