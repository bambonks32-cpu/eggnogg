-- Map 4 (SWORDSKETBRAWL): what scores, and what happens after a point.
return { map = 4, settle_ticks = 0, run = function(lab)
  local C = lab.include("common")
  local function sc() return lab.peek(0x55A314, 0, "i32"), lab.peek(0x55A318, 0, "i32") end
  lab.note("T1 hold right 500 ticks, events")
  C.start(lab, {})
  lab.run(500, "right", nil, { events = true })
  lab.note(("T1 score %d-%d p0 x %.0f y %.0f"):format(sc(), 0, lab.p(0).x, lab.p(0).y))
  lab.note("T2 right+attack held from tick 1 for 18 then right, 400 ticks, events")
  C.start(lab, {})
  lab.run(400, function(t) if t <= 18 then return "right+attack" end return "right" end, nil, { events = true })
  -- throw timing sweep: right until k, then attack 18 (with right), aims
  for _, aim in ipairs({ "", "+up", "+down" }) do
    for k = 1, 61, 4 do
      C.start(lab, {})
      local first
      lab.run(300, function(t)
        if t >= k and t < k + 18 then return "right+attack" .. ((t >= k + 12) and aim or "") end
        return "right" end, nil, { log = false, stop = function(t) local a = sc(); if a > 0 then first = t return true end end })
      lab.note(("SWEEP aim '%s' k %d -> first point %s"):format(aim, k, tostring(first)))
    end
  end
end }
