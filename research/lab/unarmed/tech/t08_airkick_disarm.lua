-- ENV=flat. Unarmed jump toward an armed mid-guard dummy 44 px away, air kick 14 ticks after the jump: 25 damage and the sword is knocked loose.
return function(lab)
  stand(lab, 700, 1, 744, -1, false, true)
  lab.run(80, { { 1, 1, "right+jump" }, { 1, 30, "right" }, { 15, 15, "attack" } }, nil, { log = false })
  local ok = not lab.p(1).sword and HP(lab, 1) == 75 and not lab.p(0).dead
  verdict(lab, "t08 air kick disarm", ok, ("dummy sword=%s hp=%d kicker dead=%s"):format(tostring(lab.p(1).sword), HP(lab, 1), tostring(lab.p(0).dead)))
end
