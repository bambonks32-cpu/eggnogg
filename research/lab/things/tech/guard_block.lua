-- Throw block: P1 throws neutral from 160 px; P0 holds a low guard (down) and deflects it (c5 R1 D160 N guard down).
return function(lab)
  local K = lab.include("tk")
  K.setup(lab, 600, 760, true)
  local d1, d0 = K.go(lab, 140, { {1, 140, "down"} }, { {1, 16, "left"}, {2, 21, "attack"} })
  local ok = not d0
  return K.report(lab, "guard_block", ok, "P0 dead " .. tostring(d0) .. ", P1 dead " .. tostring(d1))
end
