return { map = 1, run = function(lab)
  local body = lab.include("b6body")
  local CASES = {}
  for x = 1792, 1832, 8 do CASES[#CASES + 1] = { 0, x, nil, vx0 = 1650 } end
  for x = 1856, 1896, 8 do CASES[#CASES + 1] = { 1, x, nil, vx0 = 2000 } end
  body(lab, CASES, { "punch", "kick", "walk", "slide" }, { 12, 24 }, 4, { { "none", nil }, { "toward", "left" } }, { 0, 6, 12 })
end }
