-- a15b: ring-out tables on single-hazard maps (maps/hzpit, hzwater, hzspikes, hzmine: hazard at x 656..704, mine 672..688).
-- (P) push of aerial results on flat floor (x ~850); (R) victim e px right of the hazard, attacker jumps in from the right;
-- (O) hzpit: attacking across the pit from a running jump.
return function(lab)
  local G, C, A = lab.include("common3").setup(lab)
  local name = G.gettile(680, 152) == G.EMPTY and "pit" or "?"
  local t9 = G.gettile(664, 152)
  local mt = G.gettile(680, 152)
  lab.note(("tiles at floor: x664 id %s, x680 id %s"):format(tostring(t9), tostring(mt)))
  local kind = ({ [20] = "pit", [15] = "water", [5] = "spikes", [6] = "mine" })[mt] or ("id" .. tostring(mt))
  local edge = kind == "mine" and 688 or 704
  local H0, H1 = kind == "mine" and 672 or 656, edge
  lab.note("hazard kind " .. kind)
  ------------------------------------------------------------------ P push (once, on the mine map, far from the mine)
  if kind == "mine" then
    lab.section("P push")
    for _, cfg in ipairs({ { "kick", false, "una" }, { "kick", false, "mid" }, { "kick", false, "hi" }, { "fleche", true, "hi" },
      { "fleche", true, "mid" }, { "none", false, "una" }, { "none", true, "mid" } }) do
      local res = {}
      for _, gap in ipairs({ 24, 32, 40, 48, 56 }) do
        for _, k in ipairs({ 9, 13, 17, 21, 25 }) do
          lab.reset()
          local pre1, in1 = A.def(cfg[3])
          lab.place(0, { x = 900 - gap, facing = 1, sword = cfg[2] })
          lab.place(1, { x = 900, facing = -1, sword = cfg[3] ~= "una" })
          G.run(20, nil, pre1)
          local x1 = lab.p(1).x
          local landed, vxm = nil, 0
          local c = G.trial(90, function(t)
            if t > 2 and lab.p(0).grounded then landed = landed or t end
            local s = t == 1 and "jump" or ""
            if not landed then s = G.join(s, "right") end
            if cfg[1] ~= "none" and t == k then s = G.join(s, "attack") end
            return s
          end, in1, { each = function() vxm = math.max(vxm, math.abs(lab.p(1).vx)) end })
          if c ~= "." then res[#res + 1] = ("%d/%d:%s%+.0f(v%.1f)"):format(gap, k, c, lab.p(1).x - x1, vxm) end
        end
      end
      lab.note(("P %s armed=%s vs %s: %s"):format(cfg[1], tostring(cfg[2]), cfg[3], table.concat(res, " ")))
    end
  end
  ------------------------------------------------------------------ R ring-out
  local COLS = { "24/9", "32/13", "32/17", "40/13", "40/17", "40/21", "48/17", "48/21", "48/25", "56/21", "56/25", "64/25" }
  for _, atk in ipairs({ "kick", "fleche", "none" }) do
    for _, vic in ipairs({ "una", "mid", "hi" }) do
      lab.table(("R %s atk=%s vic=%s (rows e, cols gap/k; h = victim died over the hazard, H = attacker did)"):format(kind, atk, vic),
        lab.range(0, 40, 4), COLS, function(e, gk)
        local gap, k = gk:match("(%d+)/(%d+)"); gap, k = tonumber(gap), tonumber(k)
        lab.reset()
        local vx = edge + e
        local pre1, in1 = A.def(vic)
        lab.place(1, { x = vx, facing = 1, sword = vic ~= "una" })
        lab.place(0, { x = vx + gap, facing = -1, sword = atk == "fleche" })
        G.run(20, nil, pre1)
        local landed, x1d, x0d
        local c, info = G.trial(170, function(t)
          if t > 2 and lab.p(0).grounded then landed = landed or t end
          local s = t == 1 and "jump" or ""
          if not landed then s = G.join(s, "left") end
          if atk ~= "none" and t == k then s = G.join(s, "attack") end
          return s
        end, in1, { each = function(t, inf)
          if inf.d1 and not x1d then x1d = lab.p(1).x end
          if inf.d0 and not x0d then x0d = lab.p(0).x end
        end })
        local tag = ""
        if x1d and x1d >= H0 - 2 and x1d <= H1 + 2 then tag = tag .. "h" end
        if x0d and x0d >= H0 - 2 and x0d <= H1 + 2 then tag = tag .. "H" end
        return c .. tag
      end, { corner = "e" })
    end
  end
  ------------------------------------------------------------------ O across the pit
  if kind == "pit" then
    for _, atk in ipairs({ "none", "fleche", "kick" }) do
      for _, vic in ipairs({ "mid", "hi", "una", "stabhi" }) do
        lab.table(("O across pit atk=%s vic=%s (rows victim x, cols jump x / k; run from 840)"):format(atk, vic),
          { 600, 616, 632, 644 }, { "716/5", "716/9", "716/13", "716/17", "716/21", "708/5", "708/9", "708/13", "708/17", "708/21" }, function(vx, jk)
          local jx, k = jk:match("(%d+)/(%d+)"); jx, k = tonumber(jx), tonumber(k)
          lab.reset()
          local pre1, in1 = A.def(vic, { s = 40 })
          lab.place(1, { x = vx, facing = 1, sword = vic ~= "una" })
          lab.place(0, { x = 840, facing = -1, sword = atk ~= "kick" })
          G.run(20, nil, pre1)
          local J, landed
          local c, info = G.trial(160, function(t)
            local p = lab.p(0)
            if not J and p.x <= jx then J = t end
            if J and t > J + 2 and p.grounded then landed = landed or t end
            local s = landed and "" or "left"
            if J == t then s = G.join(s, "jump") end
            if J and atk ~= "none" and t == J + k - 1 then s = G.join(s, "attack") end
            return s
          end, in1)
          return c .. ((info.d0 and lab.p(0).y > 150) and "F" or "") .. ((info.d1 and lab.p(1).y > 150) and "f" or "")
        end, { corner = "vx" })
      end
    end
  end
end
