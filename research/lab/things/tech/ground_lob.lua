-- Ground lob: full down held through the whole standing wind-up: 45 deg arc, apex 44 px, kills 156..284 px (c4).
return function(lab)
  local K = lab.include("tk")
  K.setup(lab, 600, 800, false)
  local d1 = K.go(lab, 160, K.throw(2, "down"))
  return K.report(lab, "ground_lob", d1 ~= nil, "200 px target died at tick " .. tostring(d1))
end
