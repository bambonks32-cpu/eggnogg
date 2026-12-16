-- Map 1 centre room: fastest way from the start (x 1816 on the rock) out of the room (x >= 2112), player 1 parked
-- far away (terrain). Hold right; jumps at j1, j1+d1, j1+d1+d2 (0 = none). Also the same from the state right after
-- the opening punch kill (tick 74, vs idle), as leader.
return { map = 1, settle_ticks = 0, run = function(lab)
  local C = lab.include("common"); local B = lab.include("bot")
  local function search(blob, opp, label, jmax)
    local best, top = nil, {}
    for j1 = 1, jmax do
      for _, d1 in ipairs({ 0, 6, 8, 10, 12, 14, 16, 18, 20, 22, 24, 26, 28, 30, 34, 38 }) do
        for _, d2 in ipairs({ 0, 8, 12, 16, 20, 24, 28, 34 }) do
          if not (d1 == 0 and d2 > 0) then
            lab.load(blob)
            local got
            lab.run(best and best[1] - 1 or 260, function(t)
              if t == j1 or (d1 > 0 and t == j1 + d1) or (d2 > 0 and t == j1 + d1 + d2) then return "right+jump" end
              return "right" end, opp, { log = false, stop = function(t)
                local p = lab.p(0)
                if p.x >= 2112 then got = t return true end
                if p.state == 8 then return true end end })
            if got then top[#top + 1] = { got, ("j %d +%d +%d"):format(j1, d1, d2) } if not best or got < best[1] then best = { got } end end
          end
        end
      end
    end
    table.sort(top, function(a, b) return a[1] < b[1] end)
    lab.note(("CLIMB %s: %d successes"):format(label, #top))
    for i = 1, math.min(8, #top) do lab.note(("CLIMB %s %d: %s"):format(label, top[i][1], top[i][2])) end
  end
  C.start(lab, {}); lab.kill(1)
  local park = function() B.park(lab) return "" end
  lab.run(1, "", park, { log = false })
  search(lab.save(), park, "terrain-from-tick1", 80)
  C.start(lab, {})
  lab.run(74, function(t) if t == 24 then return "right+attack" end return "right" end, nil, { log = false })
  lab.note(("after punch: p1 state %d p0 x %.0f leader %d"):format(lab.p(1).state, lab.p(0).x, lab.peek(0x541E0C, 0, "i32")))
  search(lab.save(), nil, "idle-after-punch74", 60)
end }
