-- Blast field in 2D, invulnerability, ducking; mine jump sweep. ENV=hazards
return function(lab)
  local C = lab.include("common")
  local MX, FLOOR = 584, 143.85
  lab.reset()
  lab.place(1, { x = 1000, facing = -1 })
  lab.place(0, { x = 700, facing = 1 })
  lab.run(3, nil, nil, { log = false })
  local base = lab.save()
  C.trigger(MX, 150)
  lab.run(44, nil, nil, { log = false })
  local pre = lab.save()            -- next tick is the blast tick

  -- A: field. place p0 airborne at (MX+dx, FLOOR-h) with v=0, run the blast tick.
  local function cell(dx, h, opt)
    lab.load(pre)
    lab.place(0, { x = MX + dx, y = FLOOR - h, vx = 0, vy = 0, facing = 1 })
    if opt == "inv" then lab.poke(0, 0x7C, "i32", 15) end
    lab.run(1, opt == "duck" and "down" or nil, nil, { log = false })
    local p = lab.p(0)
    if p.dead then return "K" end
    local m = math.sqrt(p.vx ^ 2 + (p.vy - 0.15) ^ 2)
    if m < 0.05 then return "." end
    return ("%.1f"):format(m)
  end
  local dxs, hs = lab.range(-34, 34, 2), lab.range(0, 48, 4)
  lab.table("blast field: K killed, number = push speed, '.' untouched (rows h px above floor, cols dx)", hs, dxs, function(h, dx) return cell(dx, h) end, { corner = "h\\dx" })
  lab.table("blast field with invulnerability 15", hs, dxs, function(h, dx) return cell(dx, h, "inv") end, { corner = "h\\dx" })
  -- push direction samples
  lab.section("push vectors")
  for _, h in ipairs({ 0, 8, 16, 24, 32 }) do
    local s = {}
    for _, dx in ipairs({ 0, 8, 16, 24, 28 }) do
      lab.load(pre)
      lab.place(0, { x = MX + dx, y = FLOOR - h, vx = 0, vy = 0, facing = 1 })
      lab.poke(0, 0x7C, "i32", 15)
      lab.run(1, nil, nil, { log = false })
      local p = lab.p(0)
      s[#s + 1] = ("dx%d:(%.2f,%.2f)"):format(dx, p.vx, p.vy)
    end
    lab.note(("h=%d invuln push v: %s"):format(h, table.concat(s, " ")))
  end
  -- exact kill radius on the floor and directly above
  lab.section("radius edges")
  for dx = 20, 32, 0.5 do
    lab.load(pre) lab.place(0, { x = MX + dx, y = FLOOR, vx = 0, vy = 0 }) lab.run(1, nil, nil, { log = false })
    local p = lab.p(0)
    lab.note(("floor dx=%.1f dead=%s vx=%.3f"):format(dx, tostring(p.dead), p.vx))
  end
  for h = 10, 28, 0.5 do
    lab.load(pre) lab.place(0, { x = MX, y = FLOOR - h, vx = 0, vy = 0 }) lab.run(1, nil, nil, { log = false })
    local p = lab.p(0)
    lab.note(("above h=%.1f dead=%s vy=%.3f"):format(h, tostring(p.dead), p.vy))
  end

  -- B: mine jump. p0 stands at MX+dx from the trigger on; presses jump on run tick k
  -- (the blast happens on run tick 45). dir: nil / right (away for dx>0) / left.
  local function mj(dx, k, dir)
    lab.load(base)
    lab.place(0, { x = MX + dx, facing = 1 })
    C.trigger(MX, 150)
    local landed = false
    local inp = function(t)
      local p = lab.p(0)
      if t > k + 3 and p.grounded then landed = true end
      local s = (t == k) and "jump" or ""
      if dir and t >= k and not landed then s = s .. "+" .. dir end
      return s
    end
    local r = C.track(lab, 0, 200, inp, nil)
    if r.died then return "K", r end
    -- landing x: first tick back on ground after blast is approximated by end x when still
    return ("%.0f"):format(FLOOR - r.miny), r
  end
  lab.section("plain jump reference")
  lab.load(base) lab.place(0, { x = 700, facing = 1 }) lab.run(2, nil, nil, { log = false })
  local r = C.track(lab, 0, 80, { { 1, 1, "jump" } }) lab.note(("plain jump apex %.2f px"):format(FLOOR - r.miny))
  lab.load(base) lab.place(0, { x = 700, facing = 1 }) lab.run(2, nil, nil, { log = false })
  r = C.track(lab, 0, 80, { { 1, 40, "jump" } }) lab.note(("held jump apex %.2f px"):format(FLOOR - r.miny))
  local ks = lab.range(20, 45, 1)
  local dxs2 = lab.range(-30, 30, 3)
  lab.table("mine jump apex px (jump on tick k, blast tick 45), no direction", dxs2, ks, function(dx, k) return (mj(dx, k)) end, { corner = "dx\\k" })
  lab.table("mine jump apex px, holding right from the jump", dxs2, ks, function(dx, k) return (mj(dx, k, "right")) end, { corner = "dx\\k" })
  lab.table("mine jump: x travelled by end (holding right)", dxs2, ks, function(dx, k)
    local c, rr = mj(dx, k, "right")
    if c == "K" then return "K" end
    return ("%.0f"):format(rr.x - rr.x0)
  end, { corner = "dx\\k" })
end
