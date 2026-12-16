-- MAP=maps/fuse4 (mine centre 920 behind 4 tiles of water): standing D3 throw from 140 px lights the mine 63 ticks after the press
return function(lab)
  local C = lab.include("common"); C.reset(lab)
  lab.place(0, { x = 920 - 140, sword = true, facing = 1 }); lab.place(1, { x = 1030, sword = true, facing = -1 }); C.q(lab, 12)
  local lit
  lab.run(200, { { 1, 16, "right" }, { 2, 18, "attack" }, { 14, 16, "down" } }, nil, { log = false, each = function(t, lab)
    for _, th in ipairs(lab.things()) do if th.type == 4 and not lit then lit = t end end
  end })
  lab.note(((lit == 65) and "WORKS" or "FAILS") .. (" t09_fuse_d3: mine lit t%s (press t2, want +63 = 65)"):format(tostring(lit)))
end
