-- ENV=flat. Slide cross-up: slide through the opponent, then back+attack punches it from behind for 24 HP. XG-UNA-3
return function(lab)
  lab.reset()
  lab.place(0, { x = 745, facing = 1, sword = false }); lab.place(1, { x = 840, facing = -1, sword = false })
  lab.run(5, nil, nil, { log = false })
  local passt
  lab.run(150, function(t)
    local p0, p1 = lab.p(0), lab.p(1)
    if not passt and p0.x > p1.x + 12 then passt = t end
    if t < 30 then return "right" end
    if not passt then return (t == 30) and "right+down+jump" or "right+down" end
    if t < passt + 4 then return "down" end
    if t == passt + 8 then return "left+attack" end
    return nil end, nil, { log = false })
  local hp = lab.peek(1, 0x9A, "i8")
  lab.note(("slide_crossup: P1 hp %d (24 lost = punch from behind) -> %s"):format(hp, hp == 76 and "WORKS" or "FAILED"))
end
