return { map = 2, run = function(lab)
  local body = lab.include("b6body")
  local CASES = {}
  for x = 2368, 2408, 8 do CASES[#CASES + 1] = { 0, x, 95.85, armed = true, vx0 = 2200 } end
  body(lab, CASES, { "stab", "walk", "fleche", "slide" }, { 24, 40 }, 4, { { "none", nil } }, { 0, 6, 12 })
end }
