return function(lab)
  local E = lab.include("camp")(lab)
  for _, cfg in ipairs({ { 992, "up", 16 }, { 992, "down", 16 }, { 752, "up", 20 } }) do
    lab.reset(); lab.kill(1); lab.run(118, nil, nil, { log = false })
    lab.place(0, { x = cfg[1], facing = -1 })
    lab.run(1, nil, nil, { log = false })
    E.setseed(12345)
    lab.section(("dbg L=%d aim %s k=%d"):format(cfg[1], cfg[2], cfg[3]))
    local k = cfg[3]
    lab.run(45, function(t) local r = t - 1; if r == k then return "attack+" .. cfg[2] end return cfg[2] end, nil, { events = true })
  end
end
