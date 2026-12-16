-- Unarmed head bounce: attack pressed exactly on the bounce tick is lost; one tick later it kicks
return function(lab) local D = lab.include("D").init(lab)
  local function setup() lab.reset(); lab.place(0, { x = 900, facing = 1, sword = false }); lab.place(1, { x = 1000, facing = -1, sword = false })
    lab.run(20, nil, nil, { log = false }); lab.place(1, { x = 1000, y = 143.85 }); lab.place(0, { x = 1002, y = 110, vy = 1 }) end
  setup()
  local r = D.rec(20, nil, nil)
  local B = D.first(r, function(x, t) return t > 1 and r[t].y < r[t - 1].y end); B = B and (B - 1)
  local res = {}
  for _, k in ipairs({ 0, 1 }) do setup()
    local q = D.rec(40, function(t) return t == B + k and "attack" or nil end)
    res[k] = D.first(q, function(x) return x.l == "k" end) end
  D.res("t28_bounce_eats_attack", B and res[0] == nil and res[1] == B + 1, ("bounce %s, press@bounce->%s, press@bounce+1->%s"):format(tostring(B), tostring(res[0]), tostring(res[1])))
end
