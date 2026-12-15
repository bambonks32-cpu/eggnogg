-- Jump-forward answer: P1 throws neutral from 80 px; armed P0 jumps toward it on tick 10 (holding right):
-- the sword is deflected and P1 dies (c5 R1 D80 N jump fwd R5-25).
return function(lab)
  local K = lab.include("tk")
  K.setup(lab, 600, 680, true)
  local d1, d0 = K.go(lab, 140, { {10, 10, "jump+right"}, {10, 140, "right"} }, { {1, 16, "left"}, {2, 21, "attack"} })
  return K.report(lab, "jump_reflect", d1 ~= nil and not d0, "P1 dead " .. tostring(d1) .. ", P0 dead " .. tostring(d0))
end
