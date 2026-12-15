return function(L) lab = L
  for _, dv in ipairs({ 20, 18 }) do
    setup2(0, 880 - dv - 28, 1, 1, 880 - dv, -1)
    local h
    trial(0, 1, { { 1, 100, "up" }, { 4, 4, "up+attack" } }, function(t) if not h and HP(1) < 100 then h = t end if h and t > h then return "T" end end, 90,
      { vdirf = -1, each = function(t) local p = lab.p(1)
        if h and t >= h + 8 and t <= h + 50 and t % 2 == 0 then N("REC d%d hit+%d %s x%.2f y%.2f vx%.2f vy%.2f co=%s dead=%s", dv, t - h, S(1), p.x, p.y, p.vx, p.vy, tostring(p.col), tostring(p.dead)) end end })
  end
end
