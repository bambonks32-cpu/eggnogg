local C
return function(lab)
  C = lab.include("common"); C.setup(lab)
  lab.section("dbg A0 vs unarmed at 30, events")
  lab.reset()
  lab.place(0, { x = 760, facing = 1, sword = true }); lab.place(1, { x = 790, facing = -1, sword = false })
  lab.run(20, "", "", { log=false })
  lab.run(12, C.taps("", {1}), "", { log=false, events=true, each=function(t) lab.note(("t%d st0=%s 78=%d 18=%d st1=%s 78=%d 18=%d"):format(t, C.st(0), C.b(0,0x78), lab.peek(0,0x18,"i32"), C.st(1), C.b(1,0x78), lab.peek(1,0x18,"i32"))) end })
end
