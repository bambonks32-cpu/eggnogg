-- Last-moment trade: p1 low stab (tick 1) kills a high-guarding p0 on tick 6. p0 attack on tick 4 = double KO; tick 5 = only p0 dies; jump on tick 2 escapes
return function(lab) local D = lab.include("D").init(lab)
  local function go(b, k)
    D.setup(760, 1, true, 796, -1, true)
    local r = D.rec(40, function(t) return t == k and ("up+" .. b) or "up" end, function(t) return t == 1 and "down+attack" or "down" end)
    return (D.first(r, function(x) return x.dead end) and "0" or "") .. (D.first(r, function(x) return x.od end) and "1" or "")
  end
  local a4, a5, j2 = go("attack", 4), go("attack", 5), go("jump", 2)
  D.res("t24_last_moment_trade", a4 == "01" and a5 == "0" and j2 == "", ("atk4 dead=%s atk5 dead=%s jump2 dead=%s"):format(a4, a5, j2))
end
