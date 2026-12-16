return { map = 1, run = function(lab)
  local body = lab.include("b4body")
  local CASES = {}
  for x = 1792, 1832, 8 do CASES[#CASES + 1] = { 0, x, nil, vx0 = 1650 } end
  for x = 1856, 1896, 8 do CASES[#CASES + 1] = { 1, x, nil, vx0 = 2000 } end
  body(lab, CASES, { "stab", "walk", "fleche", "lowstab", "slide" }, { 12, 20, 28 }, 8, { { "none", nil } })
end }
