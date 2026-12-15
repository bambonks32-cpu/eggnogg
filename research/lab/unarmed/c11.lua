-- c11: drill numbers. part 1 (map uhzB): mine kick timing; part 2 (any swords map): unarmed kills armed via jump-over
return function(L) lab = L
  local env = lab.env and lab.env.name or "?"
  if env:find("uhz") then
    for _, j in ipairs({ 2, 3, 6 }) do
      for _, dv in ipairs({ 4, 10, 16, 22 }) do
        setup2(0, 832 - dv - 28, 1, 1, 832 - dv, -1)
        local r = trial(0, 1, { { 1, 200, "up" }, { j + 1, j + 1, "up+attack" } }, nil, 160)
        N("MINEDRILL up held %d ticks before attack, dummy %d px from mine: lit t%s dead t%s code %s", j, dv, tostring(r.fuse), tostring(r.vdead), tcode(r))
      end
    end
  else
    for _, g in ipairs({ { "mid", nil }, { "up", "up" }, { "down", "down" } }) do
      for _, gap in ipairs({ 24, 28, 32, 36 }) do
        setup2(0, 700, 1, 1, 700 + gap, -1, false, true)
        local landed
        local r = trial(0, 1, function(t) local p = lab.p(0)
            local tw = (lab.p(1).x >= p.x) and "right" or "left"
            if t == 1 then return "right+jump" end
            if not landed then if t > 3 and p.grounded then landed = t else return "right" end end
            return (t % 2 == 0) and ("down+" .. tw .. "+jump+attack") or ("down+" .. tw) end, g[2], 200)
        N("SWORDLESS jump-over then hop chain vs armed guard=%s gap%d: landed t%s, hits[%s] armed dead t%s, unarmed dead t%s, armed sword at end=%s",
          g[1], gap, tostring(landed), table.concat(r.hits, ","), tostring(r.vdead), tostring(r.adead), tostring(lab.p(1).sword))
      end
    end
  end
end
