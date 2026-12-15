-- Ground throw (standing, neutral): direction held from the tick before the press, attack held 20 ticks.
-- Sword leaves on press+15; an unarmed target 150 px away dies on press+49 (b4, c4).
return function(lab)
  local K = lab.include("tk")
  K.setup(lab, 600, 750, false)
  local d1 = K.go(lab, 120, K.throw(2))
  return K.report(lab, "ground_throw", d1 and d1 - 2 >= 45 and d1 - 2 <= 53, "target died at press+" .. tostring(d1 and d1 - 2))
end
