return { map = 2, run = function(lab)
  local body = lab.include("b4body")
  local CASES = {}
  for x = 2368, 2408, 8 do CASES[#CASES + 1] = { 0, x, 95.85, armed = true, vx0 = 2200 } end
  for x = 2368, 2408, 8 do CASES[#CASES + 1] = { 0, x, 47.85, armed = true, vx0 = 2200 } end
  for x = 2336, 2376, 8 do CASES[#CASES + 1] = { 1, x, 95.85, armed = true, vx0 = 2550 } end
  body(lab, CASES, { "stab", "walk", "fleche", "lowstab" }, { 20, 28, 36 }, 8, { { "none", nil } })
end }
