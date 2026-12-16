-- No jump-hold effect: holding jump 1 or 10 ticks gives the same landing tick
return function(lab) local D = lab.include("D").init(lab)
  local land = {}
  for _, h in ipairs({ 1, 10 }) do
    D.setup(600, 1, true, 1040, -1, true)
    local r = D.rec(45, function(t) return t <= h and "jump" or nil end)
    land[h] = D.first(r, function(x) return x.l == "s" end, 2)
  end
  D.res("t17_no_jump_hold", land[1] == land[10], ("landing hold1=%s hold10=%s"):format(tostring(land[1]), tostring(land[10])))
end
