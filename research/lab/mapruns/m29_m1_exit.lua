-- Map 1 centre room with a living opponent: punch on tick k (or none: push only), jumps at j1, j1+d1, j1+d1+d2.
-- Objective: player 0 crosses x 2112 (needs the kill first). Opponent: idle, then CPU.
return { map = 1, settle_ticks = 0, run = function(lab)
  local C = lab.include("common")
  for _, cpu in ipairs({ false, true }) do
    C.start(lab, { cpu = cpu })
    local blob = lab.save()
    local best, top = nil, {}
    for _, k in ipairs({ 0, 19, 21, 23, 24, 25, 27, 28 }) do
      for j1 = 2, 90, 2 do
        for _, d1 in ipairs({ 0, 10, 14, 18, 22, 26, 30, 38 }) do
          for _, d2 in ipairs({ 0, 12, 20, 24, 28, 34 }) do
            if not (d1 == 0 and d2 > 0) and j1 ~= k then
              lab.load(blob)
              local got, kill
              lab.run(best and best[1] - 1 or 300, function(t)
                local b = "right"
                if t == j1 or (d1 > 0 and t == j1 + d1) or (d2 > 0 and t == j1 + d1 + d2) then b = b .. "+jump" end
                if t == k then b = b .. "+attack" end
                return b end, nil, { log = false, stop = function(t)
                  if not kill and lab.p(1).state == 8 then kill = t end
                  local p = lab.p(0)
                  if p.x >= 2112 then got = t return true end
                  if p.state == 8 then return true end end })
              if got then
                top[#top + 1] = { got, ("punch %d jumps %d +%d +%d (kill %s)"):format(k, j1, d1, d2, tostring(kill)) }
                if not best or got < best[1] then best = { got } end
              end
            end
          end
        end
      end
    end
    table.sort(top, function(a, b) return a[1] < b[1] end)
    lab.note(("EXIT1 %s: %d successes"):format(cpu and "cpu" or "idle", #top))
    for i = 1, math.min(8, #top) do lab.note(("EXIT1 %s %d: %s"):format(cpu and "cpu" or "idle", top[i][1], top[i][2])) end
  end
end }
