-- ENV=flat. Landing slide buffer: press down+jump 3 ticks before landing; the slide starts on the 5th tick after landing. XG-MOM-1
return function(lab)
  lab.reset()
  lab.place(1, { x = 1040, facing = -1, sword = false });
  lab.place(0, { x = 560, facing = 1, sword = false })
  local land, slide, air
  lab.run(110, function(t)
    local s = "right"
    if t == 20 then s = s .. "+jump" end
    if t >= 53 then s = s .. "+down" end
    if t == 53 then s = s .. "+jump" end
    return s end, nil, { log = false, each = function(t)
     
      local p = lab.p(0)
      if t > 20 and not p.grounded then air = true end
      if air and not land and p.grounded then land = t end
      if not slide and lab.peek(0, 0x158, "u32") == 0x4262b0 and lab.peek(0, 0x88, "u8") == 1 then slide = t end end })
  lab.note(("landing_slide: landed %s, slide %s (land+%s) -> %s"):format(tostring(land), tostring(slide), land and slide and (slide - land) or "-",
    (land and slide and slide - land == 5) and "WORKS" or "FAILED"))
end
