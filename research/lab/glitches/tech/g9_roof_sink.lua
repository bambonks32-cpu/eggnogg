-- G9 demo (arena): a player above the roof (y -30) falls onto row 0, is snapped into the roof (y 15.85) and pushed
-- down into the room. Nobody can stand on top of a room.
return function(lab)
  local C = lab.include("common2")
  lab.reset()
  lab.place(1, { x = 560, y = 143.85, sword = false })
  lab.place(0, { x = 700, y = -30, facing = 1 })
  local stoodTop, snap = false, nil
  lab.run(140, "right", nil, { log = false, each = function(t, L)
    local p = L.p(0)
    if p.y <= 0.5 and p.grounded then stoodTop = true end
    if not snap and p.y > 15 and p.y < 17 then snap = t end
  end })
  local p = lab.p(0)
  local ok = snap and not stoodTop and not p.dead and p.y > 32
  lab.note(("snap tick %s, stood on top %s, end y %.1f grounded %s"):format(tostring(snap), tostring(stoodTop), p.y, tostring(p.grounded)))
  lab.note(("RESULT %s"):format(ok and "WORKS" or "FAILS"))
end
