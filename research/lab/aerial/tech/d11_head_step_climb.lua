-- WORKS 11: victim jumps next to a wall (7 px from its face) just as p0 falls on him from 60 px; bounce, then 3 wall jumps at
-- bounce+13, +18, +14 holding toward the wall: feet reach 85+ px (one wall alone: 72). (7.3)
return function(lab)
  local D = lab.include("dlib")
  lab.reset(); D.box(10, 11, 8, 21) -- wall, right face x 720
  lab.place(1, { x = 727, facing = 1, sword = false }); lab.place(0, { x = 900, facing = -1, sword = false })
  D.run(lab, 10)
  lab.place(0, { x = 727, y = D.FY - 60, vx = 0, vy = 0, facing = -1 })
  lab.poke(0, 0x90, "u8", 3)
  local bt, top, wjt, wjc, pv = nil, 1e9, {}, 0, 0
  D.run(lab, 200, function(t)
    if not bt then return "" end
    local last = wjt[#wjt] or bt
    local k = ({ 13, 18, 14 })[#wjt + 1]
    return (k and t == last + k) and "left+jump" or "left"
  end, function(t) return t == 1 and "jump" or "" end, function(t)
    local p = lab.p(0)
    if not bt and pv > 0 and p.vy < 0 then bt = t end
    pv = p.vy
    if bt then top = math.min(top, p.y) end
    local w = lab.peek(0, 0x90, "u8"); if w > wjc then wjt[#wjt + 1] = t end; wjc = w
  end)
  return D.ok(lab, 11, "head-step climb", D.FY - top >= 85, ("top %.1f px, bounce t%s, wall jumps %s"):format(D.FY - top, tostring(bt), table.concat(wjt, ",")))
end
