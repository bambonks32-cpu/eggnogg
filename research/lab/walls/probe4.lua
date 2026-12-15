return function(lab)
  local C = lab.include("common")
  local function W() C.wall(20, 21, 18) end
  local function three(armed)
    C.setup(lab, 846, { draw = W, sword = armed })
    return C.climb(lab, { ks = { 18, 18, 14 }, hold = "toward", dir = "right", n = 52 })
  end
  lab.section("P1 armed d=1 tap after 3wj")
  three(true)
  local rec = C.trace(lab, 55, function(t) local b = t == 1 and "attack+" or ""; if t > 1 and t % 2 == 0 then b = b .. "jump+" end; return b .. "right" end)
  C.dump(lab, rec, 1, 55, "P1")
  lab.section("P2 armed d=10 hold25 death")
  three(true); lab.run(9, "right", nil, { log = false })
  lab.run(20, function(t) local b = t <= 25 and "attack+" or ""; if t > 1 and t % 2 == 0 then b = b .. "jump+" end; return b .. "right" end, nil, { events = true, things = true })
end
