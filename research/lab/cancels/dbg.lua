return function(lab)
  local C = lab.include("common"); C.init(lab)
  C.place2(600, 1, true, 1040, -1, true)
  lab.run(40, "right", nil, { log = false, each = function(t) if t % 5 == 0 then lab.note(("t%d %s x=%.1f vx=%.2f f=%d"):format(t, C.let(0), lab.peek(0,0x24,"f32"), lab.peek(0,0x34,"f32"), lab.peek(0,0x98,"i8"))) end end })
end
