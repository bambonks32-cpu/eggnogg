-- Reference climb 3 (expert, armed): 1-tile chimney 8 tiles deep (faces 784 / 800, wall tops y 224 = 128 px).
-- Start standing inside it. Endless-climb loop until the feet clear the top, then hold left onto the left wall top.
return function(lab, SIDE) local L = lab.include("twlib")
  lab.reset(); L.box(14, 15, 14, 21); L.box(17, 18, 14, 21); lab.place(0, { x = 786, facing = 1, sword = true, from_y = 345 }); L.park(lab, SIDE or "L")
  lab.run(6, nil, nil, { log = false })
  local wjc, lastside, atk, top = 0, nil, -100, nil
  lab.run(900, function(t, lab)
    local p = lab.p(0); local w = L.wj(lab); local st = L.st(lab, 0)
    if t == 1 then return "jump+left" end
    if L.FL - p.y > 131 and t > atk + 30 then return "left" end
    if w > wjc and st == "jump" and not p.grounded then lastside = p.vx > 0 and "L" or "R"; if lastside == "L" then atk = t end end
    wjc = w
    if t == atk then return "attack+left" end
    if st == "jump" then
      local b = (lastside == "L" and t > atk) and "right" or "left"
      if lastside == "R" then b = "left" end
      local nearL = p.x - 784 <= 6
      if (nearL and (lastside ~= "R" or p.x - 784 <= 1)) or (not nearL and lastside ~= "R") then if t % 2 == 0 then b = b .. "+jump" end end
      return b
    end
    return "left" end, nil, { log = false, each = function(t) L.keep(lab); local p = lab.p(0); if not top and p.grounded and math.abs(p.y - 223.85) < 1 then top = t end end })
  return L.ok(lab, "ref_chimney", top ~= nil, ("on top of the chimney at t%s"):format(tostring(top))) end
