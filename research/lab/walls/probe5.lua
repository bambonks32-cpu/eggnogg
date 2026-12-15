return function(lab)
  local C = lab.include("common")
  local function sh() C.box(14, 15, 3, 21); C.box(17, 18, 3, 21) end
  lab.section("w1 armed: hang on left wall then wj + attack at kA=1")
  C.setup(lab, C.cx(16) + 1, { draw = sh, sword = true, facing = 1 })
  local rec = C.trace(lab, 30, { {1,1,"jump"}, {1,30,"left"} })
  C.dump(lab, rec, 18, 30, "hang")
  rec = C.trace(lab, 45, { {1,1,"jump"}, {2,2,"attack"}, {1,45,"right"} })
  C.dump(lab, rec, 1, 45, "wjatk")
end
