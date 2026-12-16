-- map 0 room 7 probes: holes and the pillar, P1 parked
return { map = 0, settle_ticks = 0, run = function(lab)
  local C = lab.include("common"); local B = lab.include("bot")
  local function setup(x, vx)
    C.start(lab, {}); C.teleport(lab, x, nil, vx); B.park(lab); lab.run(2, "right", nil, { log = false, each = function() B.park(lab) end })
  end
  -- A: hold right only from 3700 at full speed: what happens at the 1-wide holes?
  setup(3700, 2.1)
  local tr = {}
  lab.run(200, "right", nil, { log = false, each = function(t) B.park(lab) local p = lab.p(0)
    if t % 3 == 0 then tr[#tr+1] = ("%d:%.0f,%.0f%s"):format(t, p.x, p.y, p.grounded and "" or "a") end end })
  lab.note("A hold right: " .. table.concat(tr, " "))
  lab.note(("A final room %d active %d dead %s"):format(lab.p(0).room, lab.active_room(), tostring(lab.p(0).dead)))
  -- B: same unarmed
  setup(3700, 2.5); lab.place(0, { sword = false })
  tr = {}
  lab.run(200, "right", nil, { log = false, each = function(t) B.park(lab) local p = lab.p(0)
    if t % 3 == 0 then tr[#tr+1] = ("%d:%.0f,%.0f%s"):format(t, p.x, p.y, p.grounded and "" or "a") end end })
  lab.note("B unarmed hold right: " .. table.concat(tr, " "))
end }
