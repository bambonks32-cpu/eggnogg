-- Map 4: which throws from near the start put P0's sword into P0's pool. Walk right w ticks, then press
-- right+attack (standing/running throw), hold attack 14 more ticks with the aim on the last a ticks.
return { map = 4, settle_ticks = 0, run = function(lab)
  local C = lab.include("common"); local B = lab.include("bot")
  local function sc() return lab.peek(0x55A314, 0, "i32") end
  local aims = { { "N", "", 0 } }
  for a = 1, 5 do aims[#aims + 1] = { "U" .. a, "+up", a }; aims[#aims + 1] = { "D" .. a, "+down", a } end
  for _, mode in ipairs({ "parked", "idle" }) do
    for w = 0, 40, 2 do
      local row = {}
      for _, A in ipairs(aims) do
        C.start(lab, {})
        if mode == "parked" then lab.kill(1) end
        local first, p1d
        lab.run(260, function(t)
          if t <= w then return "right" end
          if t == w + 1 then return "right+attack" end
          if t <= w + 15 then return "attack" .. ((t > w + 15 - A[3]) and A[2] or "") end
          return ""
        end, mode == "parked" and function() B.park(lab) return "" end or nil, { log = false, stop = function(t)
          if lab.p(1).state == 8 and not p1d and mode == "idle" then p1d = t end
          if sc() > 0 then first = t return true end end })
        row[#row + 1] = ("%s:%s%s"):format(A[1], first and tostring(first) or "-", p1d and ("k" .. p1d) or "")
      end
      lab.note(("THROW %s w %d x0 %.0f | %s"):format(mode, w, 0, table.concat(row, " ")))
    end
  end
end }
