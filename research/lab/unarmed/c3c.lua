return function(L) lab = L
  for _, vi in ipairs({ "none", "T" }) do
    setup2(0, 880 - 10 - 28, 1, 1, 870, -1)
    trial(0, 1, { { 1, 200, "up" }, { 4, 4, "up+attack" } }, vi ~= "none" and vi or nil, 50, { vdirf = -1, each = function(t)
      local p = lab.p(1)
      N("TR %s t%d V %s x%.2f y%.2f vx%.2f g%s hp%d | A %s x%.2f", vi, t, S(1), p.x, p.y, p.vx, tostring(p.grounded), HP(1), S(0), lab.p(0).x) end })
  end
end
