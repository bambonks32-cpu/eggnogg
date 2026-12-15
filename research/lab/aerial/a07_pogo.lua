-- a07: pogo (repeated head bounce): duty cycle, victim escapes, attacks after a bounce
return function(lab)
  local C = lab.include("common"); C.setup(lab)
  local A = lab.include("common2"); A.setup(lab, C)
  local FY = 143.85
  local function setup(dx, h, arm0, def)
    lab.reset()
    local pre1 = A.def(def)
    lab.place(1, { x = 800, facing = -1, sword = def ~= "una" })
    lab.place(0, { x = 700, facing = 1, sword = arm0 })
    lab.run(30, nil, pre1, { log = false })
    lab.place(0, { x = 800 + dx, y = FY - h, vx = 0, vy = 0, facing = 1, sword = arm0 })
  end
  local function bouncer()
    local st = { n = 0, last = 0, ticks = {} }
    st.each = function(t)
      local vy = lab.p(0).vy
      if vy < -1.7 and st.last >= 0 then st.n = st.n + 1; st.ticks[#st.ticks + 1] = t end
      st.last = vy
    end
    return st
  end
  -- a. duty cycle, no input
  for _, arm0 in ipairs({ false, true }) do
    for _, def in ipairs({ "una", "mid" }) do
      for _, dx in ipairs({ 0, 4, -4, 8 }) do
        setup(dx, 30, arm0, def)
        local b = bouncer(); local sq = 0
        lab.run(600, nil, nil, { log = false, each = function(t) b.each(t); if C.st(1) == "duck" then sq = sq + 1 end end })
        lab.note(("pogo p0 %s on p1 %s dx=%d: %d bounces in 600 ticks (first %s, period %s), p1 in squash %d/600, end p0 %s x=%.2f y=%.2f p1 x=%.2f hp=%d"):format(
          arm0 and "armed" or "unarmed", def, dx, b.n, tostring(b.ticks[1]), b.ticks[3] and tostring(b.ticks[3] - b.ticks[2]) or "-", sq, C.sh(0), lab.p(0).x, lab.p(0).y, lab.p(1).x, C.hp(1)))
      end
    end
  end
  -- b. victim escapes: at every squash exit the victim does X (buffered or held)
  local ESC = {
    { "jump buffered", function(t, s) return (s >= 8 and s <= 12) and "jump" or nil end },
    { "hold left", function(t, s) return "left" end },
    { "hold right (under p0)", function(t, s) return "right" end },
    { "attack buffered", function(t, s) return (s >= 8 and s <= 12) and "attack" or nil end },
    { "duck: down + jump buffered", function(t, s) return (s >= 8 and s <= 12) and "down+jump" or "down" end },
    { "jump on exit +3", function(t, s) return (s == 18) and "jump" or nil end },
  }
  for _, arm0 in ipairs({ false, true }) do
    for _, def in ipairs({ "una", "mid" }) do
      for _, e in ipairs(ESC) do
        setup(0, 30, arm0, def)
        local b = bouncer(); local sqstart, sq = nil, 0
        local prevduck = false
        local c, info = A.trial(300, nil, function(t)
          local d = C.st(1) == "duck"
          if d and not prevduck then sqstart = t end
          prevduck = d
          if not sqstart then return nil end
          local s = (t - sqstart + 1)
          local r = e[2](t, s)
          if r == "jump" or r == "attack" then
            -- tap: only on the first tick of the window
            if s ~= 8 and s ~= 18 then r = nil end
          end
          if r == "down+jump" and s ~= 8 then r = "down" end
          return r
        end, { each = function(t) b.each(t); if C.st(1) == "duck" then sq = sq + 1 end end })
        if e[1] == "jump buffered" and def == "una" then lab.note("  bounce ticks: " .. table.concat(b.ticks, ",")) end
        lab.note(("escape %-26s p0 %s p1 %s: bounces %d, squash %d/300, outcome %s, end p0 %s (%.1f,%.1f) p1 %s (%.1f,%.1f) hp0 %d hp1 %d"):format(e[1], arm0 and "armed" or "unarmed", def, b.n, sq, c,
          C.sh(0), lab.p(0).x, lab.p(0).y, C.sh(1), lab.p(1).x, lab.p(1).y, C.hp(0), C.hp(1)))
      end
    end
  end
  -- a2. steering pogo: p0 holds toward p1 whenever |dx| > tol while airborne
  for _, tol in ipairs({ 0, 1, 2, 4 }) do
    for _, dx in ipairs({ 4, 6, 8 }) do
      setup(dx, 30, false, "una")
      local b = bouncer(); local sq = 0
      lab.run(600, function(t) local d = lab.p(1).x - lab.p(0).x; if d > tol then return "right" elseif d < -tol then return "left" end end, nil,
        { log = false, each = function(t) b.each(t); if C.st(1) == "duck" then sq = sq + 1 end end })
      lab.note(("steer pogo tol %d start dx %d: %d bounces / 600, squash %d/600, end dx %.2f p0 %s"):format(tol, dx, b.n, sq, lab.p(0).x - lab.p(1).x, C.sh(0)))
    end
  end
  -- c2. armed: drop at offset dx (behind = negative facing right... p0 faces right), air fleche s ticks after bounce
  for _, def in ipairs({ "una", "mid", "hi" }) do
    lab.table(("armed pogo, air fleche s ticks after first bounce, victim %s; rows start dx"):format(def),
      { -8, -6, -4, 0, 4, 6, 8 }, lab.range(1, 26, 1), function(dx, s)
        local _, in1 = A.def(def)
        setup(dx, 30, true, def)
        lab.run(40, nil, in1, { log = false, stop = function(t) return lab.p(0).vy < -1.7 end })
        local c = A.trial(80, function(t) if t == s then return "attack" end end, in1)
        return c
      end, { corner = "dx" })
  end
  -- c. attack after a bounce: p0 taps attack at s ticks after the bounce (holding a direction or not)
  for _, arm0 in ipairs({ true, false }) do
    for _, hold in ipairs({ "", "right", "left" }) do
      lab.table(("attack s ticks after bounce, p0 %s holding '%s'; rows victim"):format(arm0 and "armed (air fleche)" or "unarmed (kick)", hold),
        { "una", "mid", "hi", "lo" }, lab.range(1, 30, 1), function(def, s)
          local _, in1 = A.def(def)
          setup(0, 30, arm0, def)
          local tb
          lab.run(40, nil, in1, { log = false, stop = function(t) if lab.p(0).vy < -1.7 then tb = t; return true end end })
          local c = A.trial(80, function(t) local r = hold; if t == s then r = r .. "+attack" end; return r end, in1)
          return c
        end, { corner = "victim" })
    end
  end
end
