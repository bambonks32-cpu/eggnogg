-- b1: strike selection, reach, active window (teleport probe), traces, held direction at press
return function(L) lab = L
  lab.section("A selection/reach")
  for _, beh in ipairs({ true, false }) do
    local rows = {}
    for g = 6, 40 do
      setup(760, 1, 760 + g, beh and 1 or -1)
      local r = rec(60, { { 1, 1, "attack" } }, (not beh) and "up" or nil)
      local a, v = r.p[0], r.p[1]
      local ss, se = span(v, "stun")
      N("SEL behind=%s gap=%d A=%s hit=%s vstun=%s..%s vdx=%.1f afrz=%d vfrz=%d act=%s", tostring(beh), g, stseq(a), hs(v),
        tostring(ss), tostring(se), v.dx, a.frz, v.frz, actr(a))
    end
  end
  -- B: active window by teleport probe
  lab.section("B active window")
  for _, kind in ipairs({ { "punch", 16 }, { "kick", 28 } }) do
    for _, beh in ipairs({ true }) do
      local line = {}
      for _, g in ipairs({ 8, 12, 16, 20, 22, 24, 26, 28, 30, 32, 34 }) do
        local s = ""
        for k = 1, 30 do
          setup(760, 1, 760 + kind[2], 1)
          lab.run(1, "attack", nil, { log = false })
          local st = S(0)
          put(1, 1000, 1)
          if k > 1 then lab.run(k - 1, nil, nil, { log = false }) end
          put(1, lab.p(0).x + g, 1)
          local h0 = HP(1)
          lab.run(1, nil, nil, { log = false })
          local c = (HP(1) < h0) and "X" or "."
          if S(0) ~= st then c = "_" end
          s = s .. c
        end
        N("ACT %s gap=%2d ticks1-30 %s", kind[1], g, s)
      end
    end
  end
  -- C: traces
  lab.section("C traces")
  for _, c in ipairs({ { 16, 1, "punch hit behind" }, { 28, 1, "kick hit behind" }, { 16, -1, "punch blocked" }, { 28, -1, "kick blocked" }, { 80, -1, "kick whiff" }, { 16, -1, "punch hit front(vic up)", "up" } }) do
    setup(760, 1, 760 + c[1], c[2])
    N("TRACE %s", c[3])
    lab.run(36, { { 1, 1, "attack" } }, c[4], { log = false, each = function(t)
      local p0, p1 = lab.p(0), lab.p(1)
      N("  t%02d A %s x%.2f vx%.2f sp%d fr%d tm%d c89=%d act%d | V %s x%.2f vx%.2f sp%d fr%d hp%d r99=%d", t, S(0), p0.x, p0.vx, p0.sprite,
        F(0, 0x0d, "i8"), p0.timer, F(0, 0x89, "i8"), ACT(0) and 1 or 0, S(1), p1.x, p1.vx, p1.sprite, F(1, 0x0d, "i8"), HP(1), F(1, 0x99, "i8"))
    end })
  end
  -- D: held direction at the press (and pre-held 8 ticks), gaps
  lab.section("D held dir at press")
  for _, g in ipairs({ 14, 20, 24, 28, 36, 50 }) do
    for _, d in ipairs({ "", "right", "left", "up", "down", "down+right", "up+right", "left+right" }) do
      for _, pre in ipairs({ 0, 8 }) do
        setup(760, 1, 760 + g, 1)
        local in0 = { { pre + 1, pre + 1, "attack" } }
        if d ~= "" then in0[2] = { 1, pre + 40, d } end
        local r = rec(pre + 40, in0, nil)
        N("DIR gap=%d dir=%s pre=%d A=%s hit=%s adx=%.1f vdx=%.1f", g, d == "" and "none" or d, pre, stseq(r.p[0]), hs(r.p[1]), r.p[0].dx, r.p[1].dx)
      end
    end
  end
end
