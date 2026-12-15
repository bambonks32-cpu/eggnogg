-- invisible room border (default arena, no leader): wall jump / hang at x 528 and 1056?
return function(lab)
  local C = lab.include("common")
  for _, side in ipairs({ "L", "R" }) do
    lab.reset()
    local x = side == "L" and 540 or 1044
    local tow = side == "L" and "left" or "right"
    lab.place(0, { x = x, facing = side == "L" and -1 or 1, sword = false })
    lab.place(1, { x = side == "L" and 1000 or 580, sword = false })
    lab.run(5, nil, nil, { log = false })
    local r = C.trace(lab, 80, function(t) if t < 30 then return tow end; if t == 30 then return "jump+" .. tow end; if t == 40 then return "jump" end; return tow end)
    lab.note(("border %s: x at t29 %.2f, after jump t40 %s | t41 %s | t80 %s, leader %s room %s"):format(side, r[29].x, C.fmt(r[40]), C.fmt(r[41]), C.fmt(r[80]), tostring(lab.leader()), tostring(lab.active_room())))
  end
end
