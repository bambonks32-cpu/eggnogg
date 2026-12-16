return function(lab)
  local C = lab.include("common"); C.init(lab)
  lab.reset()
  lab.place(0, { x = 620, facing = 1, sword = true })
  lab.place(1, { x = 545, facing = -1, sword = false })
  lab.run(20, nil, nil, { log = false })
  lab.run(60, "right", nil, { log = false })
  local seq = {}
  lab.run(80, function(t) if t == 1 then return 4 + 2 end if t == 38 then return 1 end if t > 38 then return 0 end return 4 end, nil, { log = false, each = function(t)
    seq[#seq + 1] = ("%d:%s%d/%.2f/%.1f"):format(t, C.let(0), lab.peek(0, 0x8C, "u32"), lab.peek(0, 0x34, "f32"), lab.peek(0,0x28,"f32"))
  end })
  lab.note(table.concat(seq, " "))
  -- glide stab
  lab.run(30, "right", nil, { log = false })
  seq = {}
  lab.run(30, function(t) if t == 1 then return 1 end return 0 end, nil, { log = false, each = function(t)
    seq[#seq + 1] = ("%d:%s%d/%.2f"):format(t, C.let(0), lab.peek(0, 0x8C, "u32"), lab.peek(0, 0x34, "f32"))
  end })
  lab.note(table.concat(seq, " "))
end
