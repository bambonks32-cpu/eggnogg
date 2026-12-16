-- Maps 2/3: player 1 waits under player 0's block. Run right until t1 (optionally jump at tj), then hold left
-- for L ticks (turn back), then left+attack held 15 ticks (throw) with aim on the last a ticks. Also the mirror:
-- stop under/next to the block and throw. Result: kill tick or '-' / D (player 0 died).
return function(lab)
  local C = lab.include("common")
  local aims = { { "N", "", 0 }, { "D2", "+down", 2 }, { "D5", "+down", 5 }, { "U1", "+up", 1 } }
  for _, cpu in ipairs({ false, true }) do
    local best
    for t1 = 10, 90, 4 do
      local cells = {}
      for _, L in ipairs({ 0, 4, 8, 14, 20, 30 }) do
        for _, A in ipairs(aims) do
          C.start(lab, { cpu = cpu })
          local kill, die
          lab.run(t1 + L + 60, function(t)
            if t < t1 then return "right" end
            if t < t1 + L then return "left" end
            local k = t - t1 - L
            if k == 0 then return "left+attack" end
            if k <= 14 then return "left+attack" .. ((k > 14 - A[3]) and A[2] or "") end
            return ""
          end, nil, { log = false, stop = function(t)
            if not kill and lab.p(1).state == 8 then kill = t end
            if not die and lab.p(0).state == 8 then die = t end
            return kill or die end })
          if kill then cells[#cells + 1] = ("L%d%s:K%d"):format(L, A[1], kill) end
          if kill and (not best or kill < best[1]) then best = { kill, t1, L, A[1] } end
        end
      end
      if #cells > 0 then lab.note(("OPENB %s t1 %d | %s"):format(cpu and "cpu" or "idle", t1, table.concat(cells, " "))) end
    end
    lab.note(("BESTB %s %s"):format(cpu and "cpu" or "idle", best and ("kill %d: right to %d, left %d, throw %s"):format(best[1], best[2], best[3], best[4]) or "none"))
  end
end
