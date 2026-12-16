-- MAP=maps/box9: jump, attack on jump tick 10 (neutral) with the wall 32 px ahead; jump 21 ticks after the press,
-- catch the rebound in the air and throw again from the same jump: 35 ticks between releases
return function(lab)
  local C = lab.include("common"); C.reset(lab)
  lab.place(0, { x = 1040 - 32, sword = true, facing = 1 }); lab.place(1, { x = 560, sword = true, facing = 1 }); C.q(lab, 12)
  local rels, c = {}, nil
  lab.run(160, function(t)
    local b = ""
    if t == 1 or t == 11 + 21 then b = "jump" end
    if t >= 11 and t <= 27 then b = b .. "+attack" end
    if c and t >= c + 1 and t <= c + 17 then b = b .. "+attack" end
    return b
  end, nil, { log = false, each = function(t, lab)
    local p = lab.p(0)
    if not p.sword and (#rels == 0 or (c and #rels == 1)) then rels[#rels + 1] = t end
    if #rels == 1 and p.sword and not c then c = t end
  end, stop = function() return #rels >= 2 or lab.p(0).dead end })
  local gap = rels[2] and (rels[2] - rels[1])
  lab.note(((gap == 35) and "WORKS" or "FAILS") .. (" t05_boomerang_rethrow: releases %s and %s, catch %s, gap %s (want 35)"):format(tostring(rels[1]), tostring(rels[2]), tostring(c), tostring(gap)))
end
