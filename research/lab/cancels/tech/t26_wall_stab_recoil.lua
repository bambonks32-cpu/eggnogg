-- Stab into a wall (ENV=walls, touching w6): the stab lasts 35 ticks (stance 36) instead of 23
return function(lab) local D = lab.include("D").init(lab)
  D.setup(lab.spots.w6.left.x, 1, true, 792, -1, true)
  local r = D.rec(45, function(t) return t == 1 and "attack" or nil end)
  local s = D.first(r, function(x) return x.l == "s" end)
  D.res("t26_wall_stab_recoil", s == 36, "stance on tick " .. tostring(s))
end
