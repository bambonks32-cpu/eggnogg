-- Air throw: jump, press attack on jump tick 10 and hold; neutral kills a standing target at 84..256 px (c4).
return function(lab)
  local K = lab.include("tk")
  K.setup(lab, 600, 750, false)
  local d1 = K.go(lab, 140, K.jthrow(10))
  return K.report(lab, "air_throw", d1 ~= nil and not lab.p(0).dead, "target died at tick " .. tostring(d1))
end
