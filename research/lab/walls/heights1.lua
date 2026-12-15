return function(lab)
  local C = lab.include("common")
  local B = lab.include("heights_body")
  B.run(lab, {
    { name = "single wall, hold toward", draw = function() C.wall(20, 21, 18) end, x = 846, dir = "right", hold = "toward" },
  })
end
