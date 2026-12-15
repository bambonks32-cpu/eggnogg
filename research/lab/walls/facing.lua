-- facing control after a wall jump (armed, open single wall, both sides)
return function(lab)
  local C = lab.include("common")
  local FL = C.FLOOR - 0.15
  local function WL() C.box(14, 15, 3, 21) end      -- wall face x 784 (player on its right)
  local function WR() C.box(24, 25, 3, 21) end      -- wall face x 912 (player on its left)
  for _, side in ipairs({ "L", "R" }) do
    local tow = side == "L" and "left" or "right"
    local away = side == "L" and "right" or "left"
    lab.table("wall " .. side .. ": cell = facing at wj tick, at tA, at stab start; frozen ticks; stab-end dx from wall face",
      { "away@0..", "back@0..", "back@1..", "back@tA", "back@tA-1", "none", "back+away" }, { 1, 2, 3, 5 }, function(hm, tA)
      C.setup(lab, side == "L" and 786 or 910, { draw = side == "L" and WL or WR, facing = side == "L" and 1 or -1, sword = true })
      lab.run(30, { {1,1,"jump"}, {1,30,tow} }, nil, { log = false })   -- hang
      local f0 = lab.p(0).facing
      local rec = C.trace(lab, 40, function(t)
        local b = {}
        if t == 1 then b[#b+1] = "jump" end
        if t == 1 + tA then b[#b+1] = "attack" end
        local k = t - 1
        if hm == "away@0.." then b[#b+1] = away
        elseif hm == "back@0.." then b[#b+1] = tow
        elseif hm == "back@1.." and k >= 1 then b[#b+1] = tow
        elseif hm == "back@tA" and k == tA then b[#b+1] = tow
        elseif hm == "back@tA-1" and k >= tA - 1 and k <= tA then b[#b+1] = tow
        elseif hm == "back+away" then b[#b+1] = "left+right" end
        return table.concat(b, "+")
      end)
      local ts = C.first(rec, function(r) return r.st == "stab" end)
      local te = C.first(rec, function(r, t) return ts and t > ts and r.st ~= "stab" end)
      local fr = 0; for t = 1, 40 do if rec[t].frz > 0 then fr = fr + 1 end end
      local face = side == "L" and 784 or 912
      return ("%d,%d,%s fr%d end t%s dx%.1f"):format(rec[1].facing, rec[1 + tA].facing, ts and tostring(rec[ts].facing) or "-", fr, tostring(te),
        te and math.abs(rec[te].x - face) or -1)
    end, { corner = "hold" })
  end
end
