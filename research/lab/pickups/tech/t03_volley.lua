-- ENV=flat: air catch of a falling sword, attack the next tick -> release catch+16
return function(lab)
  local C = lab.include("common"); C.reset(lab)
  lab.place(0, { x = 640, sword = false, facing = 1 }); lab.place(1, { x = 545, sword = true, facing = 1 }); C.q(lab, 12)
  local c, rel
  lab.run(80, function(t) local b = (t == 1) and "jump" or ""; if c and t >= c + 1 and t <= c + 20 then b = b .. "+attack" end; return b end, nil,
    { log = false, each = function(t, lab)
      if t == 10 then C.spawn(lab, lab.p(0).x + 2, lab.p(0).y - 20, 0, 1.0, 120) end
      local p = lab.p(0)
      if p.sword and not c then c = t end
      if c and not p.sword and not rel then rel = t end
    end })
  lab.note(((c and rel == c + 16) and "WORKS" or "FAILS") .. (" t03_volley: caught t%s, released t%s"):format(tostring(c), tostring(rel)))
end
