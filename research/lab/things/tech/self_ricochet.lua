-- Self-ricochet: neutral throw with the wall 50 px ahead (map box): the rebound kills the idle thrower on press+47 (b5).
return function(lab)
  local K = lab.include("tk")
  K.setup(lab, 990, 560, true); lab.place(1, { x = 560, facing = 1 }); lab.run(3, nil, nil, { log = false })
  local _, d0 = K.go(lab, 80, K.throw(2))
  return K.report(lab, "self_ricochet", d0 ~= nil and d0 - 2 >= 45 and d0 - 2 <= 49, "thrower died at press+" .. tostring(d0 and d0 - 2))
end
