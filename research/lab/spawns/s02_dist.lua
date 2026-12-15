-- s02: spawn distribution over seeds and leader positions (lab.kill)
local FLOOR = 143.85
return function(lab)
  local function setseed(s) lab.poke(0x496DA0, 0, "u32", s) end
  local function seed() return lab.peek(0x496DA0, 0, "u32") end
  -- run until P1 alive again; returns tick, p1, p0, seed before respawn tick
  local function wait_respawn(in0, in1, maxt)
    local rt, sb, p1, p0
    local last = seed()
    lab.run(maxt or 300, in0, in1, { log = false, each = function(t)
      local p = lab.p(1)
      if not rt and not p.dead then rt = t; sb = last; p1 = p; p0 = lab.p(0) end
      last = seed()
    end, stop = function() return rt ~= nil end })
    return rt, p1, p0, sb
  end

  lab.section("A base 600 seeds leader 760")
  local hist = {}
  for i = 1, 600 do
    lab.reset()
    setseed(i * 2654435761 % 4294967296)
    lab.kill(1)
    local rt, p1, p0, sb = wait_respawn()
    local k = ("%d,%.2f"):format(p1.x, p1.y)
    hist[k] = (hist[k] or 0) + 1
    if i <= 60 then lab.note(("S seed=%u rt=%d sb=%u x=%.2f y=%.2f vy=%.3f f=%d sa=%u"):format(i * 2654435761 % 4294967296, rt, sb, p1.x, p1.y, p1.vy, p1.facing, seed())) end
  end
  for k, v in pairs(hist) do lab.note("A hist " .. k .. " n=" .. v) end

  lab.section("B kill tick offset, fixed seed")
  for k = 0, 40 do
    lab.reset()
    lab.run(k, nil, nil, { log = false })
    lab.kill(1)
    local rt, p1, p0, sb = wait_respawn()
    lab.note(("B k=%d rt=%d sb=%u x=%.2f y=%.2f"):format(k, rt, sb, p1.x, p1.y))
  end

  lab.section("C leader x sweep, 120 seeds each")
  for lx = 536, 1048, 4 do
    local h, mn, mx, ys = {}, 1e9, -1e9, {}
    for i = 1, 120 do
      lab.reset()
      setseed(i * 40503 + 17)
      lab.kill(1)
      lab.place(0, { x = lx, y = FLOOR, facing = 1 })
      local rt, p1, p0, sb = wait_respawn()
      if p1 then
        local x = p1.x
        h[x] = (h[x] or 0) + 1
        ys[("%.0f"):format(p1.y)] = true
        if x < mn then mn = x end
        if x > mx then mx = x end
      end
    end
    local parts = {}
    for x, n in pairs(h) do parts[#parts + 1] = ("%d:%d"):format(x, n) end
    table.sort(parts)
    local yl = {}
    for y in pairs(ys) do yl[#yl + 1] = y end
    lab.note(("C lx=%d p0x_at_rt? min=%d max=%d rel=%d..%d cols=%s ys=%s"):format(lx, mn, mx, mn - lx, mx - lx, table.concat(parts, " "), table.concat(yl, ",")))
  end
end
