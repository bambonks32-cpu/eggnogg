-- MAP=maps/hzD. G: gaps (pit or water) right after the mine (gap starts x=864), each crossing method.
-- M: two mines (856 and 888) with staggered fuses. HB: head bounce on a standing dummy.
return function(lab)
  local C = lab.include("common")
  local CX, FL = 856, 143.85
  local function frz() lab.poke(1, 0x0D, "i8", 120) end
  local function gap(kind, w)
    if kind == "pit" then C.box(21, 9, 20 + w, 11, C.EMPTY) else C.box(21, 9, 20 + w, 9, C.WATER) end
  end
  local function base(kind, w, keepmine)
    lab.reset() C.park(lab, 1)
    C.set(22, 9, C.SOLID) C.set(24, 9, C.SOLID)
    if not keepmine then C.set(20, 9, C.SOLID) end
    gap(kind, w)
  end
  local function outcome(far, n, inp, each)
    local r = {}
    lab.run(n, inp, nil, { log = false, each = function(t)
      frz() if each then each(t) end
      local p = lab.p(0)
      if not r.dead and p.dead then r.dead = t end
      if not r.ok and p.grounded and p.x > far and not p.dead then r.ok = t end
    end, stop = function() return r.dead or r.ok end })
    return r
  end
  lab.section("G gaps")
  for _, kind in ipairs({ "water", "pit" }) do
    for _, w in ipairs({ 3, 4, 5, 6 }) do
      local far = 864 + 16 * w
      -- M1 running jump at tick j (plain); find window
      local okj = {}
      for j = 100, 150 do
        base(kind, w) lab.place(0, { x = 540, facing = 1, sword = false }) lab.run(20, nil, nil, { log = false, each = frz })
        local xj
        local r = outcome(far, 260, function(t) if t == j then xj = lab.p(0).x return "right+jump" end return "right" end)
        if r.ok then okj[#okj + 1] = ("j%d(x%.0f)"):format(j, xj or -1) end
      end
      lab.note(("%s w=%d (%d px) running jump: %s"):format(kind, w, 16 * w, #okj > 0 and table.concat(okj, " ") or "NONE"))
      -- M2 slide then jump at tick j (coyote from a slide)
      local oks = {}
      for _, s in ipairs({ 110, 116, 120, 124 }) do
        for j = s + 1, s + 40 do
          base(kind, w) lab.place(0, { x = 540, facing = 1, sword = false }) lab.run(20, nil, nil, { log = false, each = frz })
          local r = outcome(far, 260, function(t)
            if t < s then return "right" elseif t == s then return "right+down+jump" elseif t == j then return "right+jump" end
            return "right+down" end)
          if r.ok then oks[#oks + 1] = ("s%d/j%d"):format(s, j) end
        end
      end
      lab.note(("%s w=%d slide-off then jump: %s"):format(kind, w, #oks > 0 and table.concat(oks, " ", 1, math.min(#oks, 30)) or "NONE"))
      -- M3 standing mine jump
      local okm = {}
      for _, pol in ipairs({ "R", "after", "LR" }) do
        for dx = 0, 7, 1 do for k = 4, 14 do
          base(kind, w, true) lab.place(0, { x = 700, facing = 1, sword = false }) lab.run(20, nil, nil, { log = false, each = frz })
          C.trigger(CX, 150)
          lab.place(0, { x = CX + dx, y = FL, vx = 0, vy = 0, facing = 1 })
          local J = 45 - k
          local r = outcome(far, 200, function(t)
            local s = (t == J) and "jump" or ""
            local d
            if pol == "R" and t >= J then d = "right" end
            if pol == "after" and t >= 45 then d = "right" end
            if pol == "LR" then if t >= J and t < 45 then d = "left" elseif t >= 45 then d = "right" end end
            return d and (s .. "+" .. d) or s end)
          if r.ok then okm[#okm + 1] = ("%s:dx%d/k%d"):format(pol, dx, k) end
        end end
      end
      lab.note(("%s w=%d standing mine jump: %d ok: %s"):format(kind, w, #okm, table.concat(okm, " ", 1, math.min(#okm, 40))))
      -- M4 running arrival on a pre-lit mine: blast tick B, jump at B-k
      local okr = {}
      for B = 120, 160, 1 do for k = 0, 16 do
        base(kind, w, true) lab.place(0, { x = 540, facing = 1, sword = false }) lab.run(20, nil, nil, { log = false, each = frz })
        local r = outcome(far, 300, function(t) if t == B - k then return "right+jump" end return "right" end,
          function(t) if t == B - 45 then C.trigger(CX, 150) end end)
        if r.ok then okr[#okr + 1] = ("B%d/k%d"):format(B, k) end
      end end
      lab.note(("%s w=%d running arrival, pre-lit mine: %d ok: %s"):format(kind, w, #okr, table.concat(okr, " ", 1, math.min(#okr, 40))))
    end
  end
  lab.section("M two mines")
  local best = { h = 0 }
  local bestl = { l = 0 }
  local single = 0
  for _, x0 in ipairs({ 856, 860, 864, 868, 872, 876, 880, 884, 892, 900 }) do
    for d = 0, 30, 2 do for _, k in ipairs({ 4, 6, 8, 10, 11, 12, 14 }) do for _, pol in ipairs({ "none", "R" }) do
      lab.reset() C.park(lab, 1) C.set(24, 9, C.SOLID)
      lab.place(0, { x = 700, facing = 1, sword = false }) lab.run(20, nil, nil, { log = false, each = frz })
      C.trigger(856, 150)
      lab.place(0, { x = x0, y = FL, vx = 0, vy = 0, facing = 1 })
      local miny, dead, land, lx = 999, nil, nil, nil
      local J = 45 - k
      lab.run(200, function(t)
        local s = (t == J) and "jump" or ""
        if pol == "R" and t >= J and not land then s = s .. "+right" end
        return s end, nil, { log = false, each = function(t)
          frz()
          if t == d then C.trigger(888, 150) end
          local p = lab.p(0)
          if not dead and p.dead then dead = t end
          if p.y < miny then miny = p.y end
          if t > J + 2 and t > 45 and not land and p.grounded then land = t lx = p.x end
        end, stop = function(t) return dead or (land and t > land) end })
      if not dead then
        local h = FL - miny
        if h > best.h then best = { h = h, x0 = x0, d = d, k = k, pol = pol } end
        if lx and lx - x0 > bestl.l then bestl = { l = lx - x0, x0 = x0, d = d, k = k, pol = pol, h = h } end
      end
    end end end
  end
  lab.note(("two mines (856 lit at 0, 888 lit at d): best apex %.1f (x0 %d d %d k %d %s); farthest travel %.1f (x0 %d d %d k %d %s, apex %.1f)"):format(
    best.h, best.x0 or -1, best.d or -1, best.k or -1, best.pol or "-", bestl.l, bestl.x0 or -1, bestl.d or -1, bestl.k or -1, bestl.pol or "-", bestl.h or -1))
  lab.section("HB head bounce")
  for _, h in ipairs({ 20, 30, 40 }) do
    lab.reset()
    C.set(20, 9, C.SOLID) C.set(22, 9, C.SOLID) C.set(24, 9, C.SOLID)
    lab.place(1, { x = 900, facing = -1, sword = false })
    lab.place(0, { x = 990, facing = -1, sword = false })
    lab.run(20, nil, nil, { log = false })
    lab.place(0, { x = 900, y = FL - h, vx = 0, vy = 0, facing = 1 })
    local s = {}
    lab.run(30, nil, nil, { log = false, each = function(t)
      local p, q = lab.p(0), lab.p(1)
      if t <= 24 then s[#s + 1] = ("%d:y%.1f vy%.2f x%.1f|%.1f"):format(t, FL - p.y, p.vy, p.x, q.x) end
    end })
    lab.note(("drop from %d px onto a standing dummy: %s"):format(h, table.concat(s, " ")))
  end
end
