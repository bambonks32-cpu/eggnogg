-- MAP=maps/hzA. Human mine-jump recipes on the floor mine at 664 (tile 656..672) and the wall mine at 952.
return function(lab)
  local C = lab.include("common")
  local FL = 143.85
  local function base()
    lab.reset()
    lab.place(1, { x = 820, facing = -1 })
    lab.run(1, nil, nil, { log = false })
  end
  -- start at sx facing right, hold right w ticks, then jump J ticks after the lighting tick, holding dir in the air
  local function recipe(sx, w, J, dir, n)
    base()
    lab.place(0, { x = sx, facing = 1 })
    lab.run(1, nil, nil, { log = false })
    local lit, blast, died, apex, jumped = nil, nil, nil, 999, false
    local inp = function(t)
      local s = ""
      if t <= w then s = "right" end
      if lit and t == lit + J then s = s .. "+jump" jumped = true end
      if dir and lit and t > lit + J and t < lit + J + 70 then s = s .. "+" .. dir end
      return s
    end
    local r = {}
    lab.run(n or 170, inp, nil, { log = false, each = function(t)
      local p = lab.p(0)
      if not lit and C.thing(lab, 4) then lit = t r.litx = p.x end
      if lit and not blast and not C.thing(lab, 4) then blast = t r.bx, r.by = p.x, p.y end
      if not died and p.dead then died = t end
      if blast and not died and p.y < apex then apex = p.y r.apx = p.x end
    end })
    r.lit, r.blast, r.died = lit, blast, died
    r.apex = FL - apex
    r.endx = lab.p(0).x
    if not lit then r.cell = "nl"
    elseif died and blast and died <= blast + 1 then r.cell = "K"
    elseif died then r.cell = ("k%.0f"):format(r.apex)
    else r.cell = ("%.0f"):format(r.apex) end
    return r
  end
  lab.section("lighting tick and position by start/hold")
  for _, sx in ipairs({ 640, 648, 652, 655 }) do
    local s = {}
    for _, w in ipairs({ 1, 2, 3, 4, 6, 8, 10 }) do
      local r = recipe(sx, w, 999, nil, 60)
      s[#s + 1] = ("w%d: lit t%s x=%s stop x=%.1f"):format(w, tostring(r.lit), r.litx and ("%.1f"):format(r.litx) or "-", r.endx)
    end
    lab.note(("start %d: %s"):format(sx, table.concat(s, " | ")))
  end
  local Js = lab.range(26, 44, 1)
  for _, cfg in ipairs({ { 648, 4 }, { 648, 6 }, { 648, 8 }, { 652, 3 }, { 640, 8 } }) do
    lab.table(("start %d hold right %d: apex px above floor after blast (jump J ticks after lighting; K = killed by blast, k = died later, plain jump 24)"):format(cfg[1], cfg[2]),
      { "none", "right", "left" }, Js, function(dir, J) return recipe(cfg[1], cfg[2], J, dir ~= "none" and dir or nil).cell end, { corner = "air dir\\J" })
  end
  lab.table("start 648 hold right 6: x travelled from the blast to the end (alive only)", { "none", "right", "left" }, Js, function(dir, J)
    local r = recipe(648, 6, J, dir ~= "none" and dir or nil)
    if r.died then return "D" end
    return ("%.0f"):format(r.endx - (r.bx or 0))
  end, { corner = "air dir\\J" })
  lab.section("over the 3-tile wall (wall 960..976, top y=96; mine 952 tile 944..960)")
  for _, sx in ipairs({ 930, 936, 940 }) do
    for _, w in ipairs({ 3, 5, 8, 12 }) do
      local s = {}
      for J = 28, 42, 1 do
        local r = recipe(sx, w, J, "right", 200)
        local over = (not r.died) and r.endx > 976
        s[#s + 1] = ("J%d:%s"):format(J, r.died and "D" or (over and ("OVER(%.0f)"):format(r.apex) or ("no(%.0f)"):format(r.apex)))
      end
      lab.note(("start %d hold %d: %s"):format(sx, w, table.concat(s, " ")))
    end
  end
end
