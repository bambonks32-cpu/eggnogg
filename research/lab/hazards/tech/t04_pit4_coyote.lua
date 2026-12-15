-- MAP=maps/hzD. 4-tile pit, no mine: run from 760, coyote jump on tick 56 (past the edge).
return function(lab)
  local C = lab.include("common")
  lab.reset() C.park(lab, 1) C.set(20, 9, C.SOLID) C.set(22, 9, C.SOLID) C.set(24, 9, C.SOLID) C.box(21, 9, 24, 11, C.EMPTY)
  lab.place(0, { x = 760, facing = 1, sword = false }) lab.run(20, nil, nil, { log = false, each = function() lab.poke(1, 0x0D, "i8", 120) end })
  local done
  lab.run(200, { { 1, 200, "right" }, { 56, 56, "jump" } }, nil, { log = false, each = function(t) lab.poke(1, 0x0D, "i8", 120)
    local p = lab.p(0) if not done and p.grounded and p.x > 928 and not p.dead then done = t end end, stop = function() return done or lab.p(0).dead end })
  lab.note(("t04 coyote jump over a 4-tile pit: goal tick %s -> %s"):format(tostring(done), done and "WORKS" or "FAILS"))
end
