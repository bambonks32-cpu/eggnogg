-- Map 1: why the runner stalls at x 2064 (end of the centre room). Terrain run (P1 parked), jj26 at 49, then right.
return { map = 1, settle_ticks = 0, run = function(lab)
  local C = lab.include("common"); local B = lab.include("bot")
  C.start(lab, {}); lab.kill(1)
  lab.run(180, function(t) if t == 49 or t == 75 then return "right+jump" end return "right" end,
    function() B.park(lab) return "" end, { events = true })
  local p = lab.p(0); lab.note(("end x %.1f y %.1f st %d"):format(p.x, p.y, p.state))
  for _, th in ipairs(lab.things()) do lab.note(("thing ty %d x %.0f y %.0f st %d"):format(th.type, th.x, th.y, th.state)) end
end }
