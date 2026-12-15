-- Reference shot 1 (far lob onto a small target): standing, up held on the LAST wind-up tick only (aim U1),
-- unarmed target 300 px away: U1 kills a standing target at 208..392 px on flat ground (c4), here about press+90.
return function(lab)
  local K = lab.include("tk")
  K.setup(lab, 600, 900, false)
  local d1 = K.go(lab, 160, K.throw(2, "up", 1))
  return K.report(lab, "ref1_far_lob", d1 ~= nil and not lab.p(0).dead, "target died at press+" .. tostring(d1 and d1 - 2))
end
