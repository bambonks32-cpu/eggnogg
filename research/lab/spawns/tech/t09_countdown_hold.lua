-- t09 hold through the countdown (arena): taps during the countdown are lost; a button HELD through it fires on the first live tick.
return function(lab)
  lab.reset()
  lab.poke(0x542048, 0, "i32", 89)
  local tj
  lab.run(100, "jump", nil, { log = false, each = function(t) if not tj and lab.p(0).state == 0 then tj = t end end })
  lab.reset()
  lab.poke(0x542048, 0, "i32", 89)
  local tt
  lab.run(100, { { 80, 80, "jump" } }, nil, { log = false, each = function(t) if not tt and lab.p(0).state == 0 then tt = t end end })
  lab.note(("t09 held jump fires at tick %s (countdown ends on tick 89); tap at 80 fires at %s -> %s"):format(tostring(tj), tostring(tt),
    (tj == 89 and tt == nil) and "WORKS" or "FAILED"))
end
