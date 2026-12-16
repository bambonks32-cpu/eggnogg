-- Map 0: fleche opening (right+up to 30, attack tap 8), then right. Events and x every 5 ticks to 160.
return { map = 0, settle_ticks = 0, run = function(lab)
  local C = lab.include("common")
  C.start(lab, {})
  lab.run(160, function(t) if t == 8 then return "right+up+attack" end if t <= 30 then return "right+up" end return "right" end, nil,
    { events = true, log = false, each = function(t) if t % 5 == 0 then local p = lab.p(0) lab.note(("t %d x %.1f y %.1f st %d vx %.2f"):format(t, p.x, p.y, p.state, p.vx)) end end })
end }
