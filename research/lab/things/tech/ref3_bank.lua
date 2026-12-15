-- Reference shot 3 (bank shot, map box): target guarding mid, 16 px from the right wall, facing the thrower 160 px
-- away. Jump, press attack on jump tick 2, neutral: the lob passes over, rebounds off the wall and kills the target
-- from behind on press+61 (c2 W, any guard).
return function(lab)
  local K = lab.include("tk")
  K.setup(lab, 1040 - 16 - 160, 1040 - 16, true)
  local d1, d0 = K.go(lab, 160, K.jthrow(2))
  return K.report(lab, "ref3_bank", d1 ~= nil and not d0, "target died at tick " .. tostring(d1) .. " (press on 2)")
end
