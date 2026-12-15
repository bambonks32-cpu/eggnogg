-- endless climb in a 1-tile shaft (armed): wall jump off the LEFT wall, stab facing back (left), stab ends at the right
-- wall, wall jump off the right wall (no stab), wall jump off the left wall again, stab... Map blankarmed.
-- Shaft: left wall cols 14-15 (face x 784), interior col 16, right wall cols 17-18 (face x 800). Wall rows 3..21.
return function(lab)
  local C = lab.include("common")
  local FL = C.FLOOR - 0.15
  local function sh() C.box(14, 15, 3, 21); C.box(17, 18, 3, 21) end
  local function S(i) return C.S(lab, i) end
  local function run(who, tA, dL, T, mirror, detail)
    lab.reset(); sh()
    local other = 1 - who
    lab.place(who, { x = 785, facing = 1, sword = true })
    lab.place(other, { x = C.PARKX, facing = -1, sword = false })
    lab.run(8, nil, nil, { log = false })
    -- hang on the left wall
    local hang = { {1,1,"jump"}, {1,30,"left"} }
    if who == 0 then lab.run(30, hang, nil, { log = false }) else lab.run(30, nil, hang, { log = false }) end
    local wjc, lastwj, lastside, atk = 0, -100, nil, -1
    local cyc, maxh, landed, frz = {}, 0, 0, 0
    local leftx = 784
    local f = function(t, lab)
      local p = S(who)
      if p.wj > wjc and p.st == "jump" and not p.grounded then
        lastwj = t - 1; lastside = p.vx > 0 and "L" or "R"
        if lastside == "L" then atk = t - 1 + tA; cyc[#cyc + 1] = ("%.0f"):format(FL - p.y) end
      end
      wjc = p.wj
      if p.frz > 0 then frz = frz + 1 end
      local b = {}
      if t == atk then b[#b + 1] = "attack"; b[#b + 1] = "left"
      elseif p.st == "jump" then
        -- near the left wall: wall jump (after dL ticks of the leftward flight)
        local nearL = p.x - leftx <= 6
        if nearL then
          if lastside ~= "R" or p.x - leftx <= dL then b[#b + 1] = (t % 2 == 0) and "jump" or "" end
        elseif lastside ~= "R" then
          if t % 2 == 0 then b[#b + 1] = "jump" end
        end
        b[#b + 1] = (lastside == "L" and t > atk) and "right" or "left"
        if lastside == "R" then b[#b] = "left" end
      else
        b[#b + 1] = "left"
      end
      return table.concat(b, "+")
    end
    local rec = {}
    lab.run(T, who == 0 and f or nil, who == 1 and f or nil, { log = false, each = function(t) rec[t] = S(who) end })
    local m = 1e9
    for t = 1, T do m = math.min(m, rec[t].y); if t > 1 and rec[t].grounded and not rec[t - 1].grounded then landed = landed + 1 end end
    if detail then for t = 1, detail do lab.note(("D t%d %s"):format(t, C.fmt(rec[t]))) end end
    local h = {}
    for i = 1, #cyc, math.max(1, math.floor(#cyc / 10)) do h[#h + 1] = cyc[i] end
    return ("max%.0f end%.0f L%d frz%d cyc%d | %s"):format(FL - m, FL - rec[T].y, landed, frz, #cyc, table.concat(h, ","))
  end
  lab.section("A endless climb table (1200 ticks; cell = max height, end height, landings, frozen ticks, cycles | stab heights)")
  for _, who in ipairs({ 0, 1 }) do
    lab.table("player " .. who, { 1, 2, 3 }, { 0.5, 1, 2, 3, 4, 6 }, function(tA, dL) return run(who, tA, dL, 1200) end, { corner = "tA\\dL" })
  end
  lab.section("B detail p0 tA=1 dL=0")
  lab.note(run(0, 1, 0.5, 150, false, 150))
end
