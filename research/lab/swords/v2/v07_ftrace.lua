local C
return function(lab)
  C = lab.include("common"); C.setup(lab)
  local function tr(name, G, g1, in1x)
    lab.section(name)
    lab.reset()
    lab.place(0, { x = 560, facing = 1, sword = true })
    lab.place(1, { x = 760, facing = -1, sword = true })
    lab.run(5, nil, g1, { log=false })
    local pressed
    C.go(160, function(t, lab)
      local gap = lab.p(1).x - lab.p(0).x
      if not pressed and gap <= G and C.st(0) == "run" then pressed = t end
      if pressed == t then return "right+attack" end
      return "right"
    end, in1x or g1, { each = function(t) if pressed and t >= pressed - 1 and t <= pressed + 40 then lab.note(("t%d | %s || %s"):format(t, C.desc(0), C.desc(1))) end end,
      stop = function() return pressed and C.dead(0) or C.dead(1) end })
  end
  tr("fleche G=30 vs mid guard (X99)", 30, "")
  tr("fleche G=46 vs up guard (K146)", 46, "up")
  tr("fleche G=70 vs up guard (K91)", 70, "up")
end
