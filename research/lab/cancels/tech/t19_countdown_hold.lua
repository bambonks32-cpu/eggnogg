-- Countdown: a tap during the countdown is lost; a button held through it fires on the first live tick (89 after poking 89)
return function(lab) local D = lab.include("D").init(lab)
  local res = {}
  for _, mode in ipairs({ "tap", "hold" }) do
    lab.reset(); lab.place(0, { x = 700, facing = 1, sword = true }); lab.place(1, { x = 1000, facing = -1, sword = true })
    lab.run(5, nil, nil, { log = false }); lab.poke(0x542048, 0, "i32", 89)
    local r = D.rec(95, function(t) if mode == "tap" then return t == 85 and "attack" or nil end return t >= 82 and t <= 90 and "attack" or nil end)
    res[mode] = D.first(r, function(x) return x.l == "b" end)
  end
  D.res("t19_countdown_hold", res.tap == nil and res.hold == 89, ("tap->%s hold->%s"):format(tostring(res.tap), tostring(res.hold)))
end
