-- shafts w=1..6 tiles: best height, best rate, first tick feet >= 32/48/64. Map blankarmed.
return function(lab)
  local C = lab.include("common")
  local FL = C.FLOOR - 0.15
  local THS = { -2.0, -1.4, -0.8, -0.3, 0.2, 0.8, 1.6 }
  local function run(w, mode, th, armed)
    lab.reset(); C.box(8, 9, 6, 21); C.box(10 + w, 11 + w, 6, 21)
    local LF, RF = 528 + 160, 528 + 16 * (10 + w)
    lab.place(0, { x = mode == "cross" and LF + 1 or LF + 1, facing = 1, sword = armed })
    lab.place(1, { x = 1040, y = 12, sword = false }); lab.poke(1, 0x0D, "u8", 250)
    lab.run(6, nil, nil, { log = false })
    local hold = mode == "cross" and "right" or "left"
    local last = -5
    local ys, best, hit = {}, 0, {}
    lab.run(170, function(t, lab)
      local p = lab.p(0); local wj = lab.peek(0, 0x90, "u8")
      if t == 1 then return "jump+" .. hold end
      if mode ~= "same" and t > 1 and wj > 0 and p.vx > 0.5 then hold = "right" elseif mode ~= "same" and wj > 0 and p.vx < -0.5 then hold = "left" end
      local b = hold
      local tt = th[wj + 1]
      local near = (p.x - LF <= 6) or (RF - p.x <= 6)
      if tt and near and p.vy >= tt and t - last > 1 and not p.grounded then b = b .. "+jump"; last = t end
      return b
    end, nil, { log = false, each = function(t) local h = FL - lab.p(0).y; ys[t] = h end })
    local mt = 0
    for t = 1, 170 do
      if ys[t] > best then best, mt = ys[t], t end
      for _, H in ipairs({ 32, 48, 64 }) do if not hit[H] and ys[t] >= H then hit[H] = t end end
    end
    return best, mt, hit
  end
  for _, armed in ipairs({ false, true }) do
    for _, w in ipairs({ 1, 2, 3, 4, 5, 6 }) do
      for _, mode in ipairs({ "same", "next", "cross" }) do
        local bh, bt, bth, f = 0, 0, "", { [32] = { 999 }, [48] = { 999 }, [64] = { 999 } }
        for _, a in ipairs(THS) do for _, b in ipairs(THS) do for _, c in ipairs(THS) do
          local th = { a, b, c }
          local h, t, hit = run(w, mode, th, armed)
          if h > bh + 0.01 then bh, bt, bth = h, t, ("%.1f,%.1f,%.1f"):format(a, b, c) end
          for _, H in ipairs({ 32, 48, 64 }) do if hit[H] and hit[H] < f[H][1] then f[H] = { hit[H], ("%.1f,%.1f,%.1f"):format(a, b, c) } end end
        end end end
        local function F(H) return f[H][1] < 999 and ("t%d(%s)"):format(f[H][1], f[H][2]) or "never" end
        lab.note(("SH armed=%s w%d %-5s: best %.1f px at t%d (th %s) rate %.2f px/t | first >=32 %s >=48 %s >=64 %s"):format(
          tostring(armed), w, mode, bh, bt, bth, bh / math.max(bt, 1), F(32), F(48), F(64)))
      end
    end
  end
end
