return function(lab)
  local C = lab.include("common")
  local B = lab.include("heights_body")
  local cfgs = {}
  for w = 1, 4 do
    cfgs[#cfgs+1] = { name = "shaft w"..w..", hold next", draw = function() C.wall(10, 10, 18); C.wall(11 + w, 11 + w, 18) end,
      x = C.cx(11) + 2, dir = "left", hold = "next", step2 = 2, step3 = 3 }
  end
  B.run(lab, cfgs)
end
