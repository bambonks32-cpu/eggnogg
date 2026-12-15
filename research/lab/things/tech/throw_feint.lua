-- Throw feint: start the wind-up, let go of attack on press+8: becomes a stab on press+8, the sword stays in hand.
return function(lab)
  local K = lab.include("tk")
  K.setup(lab, 600, 900, false)
  local st8
  lab.run(40, { {1, 16, "right"}, {2, 9, "attack"} }, nil, { log = false, each = function(t)
    if t == 10 then st8 = lab.p(0).state end end })
  local p = lab.p(0)
  return K.report(lab, "throw_feint", p.sword and st8 == 1, "state on press+8 = " .. tostring(st8) .. ", still armed = " .. tostring(p.sword))
end
