return function(L) lab = L
  local dirs = {"", "up", "down"}
  local function nm(d) return d == "" and "mid" or d end
  -- A: unarmed attacker 0 vs armed passive victim 1 holding an aim
  for _, g in ipairs({16, 28}) do
    for _, beh in ipairs({false, true}) do
      for _, ad in ipairs(dirs) do for _, vd in ipairs(dirs) do
        lab.reset(); put(0, 760, 1, false); put(1, 760+g, beh and 1 or -1, true); lab.run(12, nil, nil, {log=false})
        local r = measure(50, {{1,50,ad},{9,9,"attack"}}, (vd ~= "") and vd or nil)
        N("UvA gap=%d behind=%s att=%s vic=%s -> %s | victim sword=%d loose=%d", g, tostring(beh), nm(ad), nm(vd), rs(r),
          lab.p(1).sword and 1 or 0, #lab.things())
      end end
    end
  end
  -- B: armed attacker 1 stabs (aim held 8 ticks, attack at tick 9) at unarmed defender 0 doing a defense
  local defs = {
    stance = nil,
    duck = {{1,1,"down"},{2,40,"down"},{2,2,"down+jump"}},          -- duck entered at tick 2
    jumpE = {{3,3,"jump"}}, jumpM = {{6,6,"jump"}}, jumpL = {{9,9,"jump"}},
    up = "up", down = "down",
  }
  for _, g in ipairs({20, 30, 40}) do
    for _, ad in ipairs(dirs) do
      for _, dn in ipairs({"stance","duck","jumpE","jumpM","jumpL","up","down"}) do
        lab.reset(); put(0, 760, 1, false); put(1, 760+g, -1, true); lab.run(12, nil, nil, {log=false})
        local r = measure(60, defs[dn], {{1,60,ad},{9,9,"attack"}}, 1, 0)
        N("AvU gap=%d stab=%s def=%s -> %s | p0dead=%s", g, nm(ad), dn, rs(r), tostring(lab.p(0).dead))
      end
    end
  end
end
