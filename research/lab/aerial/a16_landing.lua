-- a16: landing follow-ups. (F) frame data with the opponent parked: what comes out and when, for presses from 10 ticks before
-- to 10 after landing, after each aerial; (K) air-kick follow-ups and kick chains; (B) after a blocked air fleche;
-- (X) cross-up; (E) empty jump into a low stab. map: maps/blank24
return function(lab)
  local G, C, A = lab.include("common3").setup(lab)
  local FY = G.FY
  local function park1() lab.place(1, { x = 1040, facing = -1, sword = false }); lab.poke(1, 0x0D, "u8", 250) end
  ------------------------------------------------------------------ F frame data
  lab.section("F frame data")
  local PRE = {
    { "arm-none", true, function(t) return t == 1 and "jump" or "" end },
    { "arm-fl9", true, function(t) return t == 1 and "jump" or (t == 9 and "attack" or "") end },
    { "arm-fl15", true, function(t) return t == 1 and "jump" or (t == 15 and "attack" or "") end },
    { "arm-fl25", true, function(t) return t == 1 and "jump" or (t == 25 and "attack" or "") end },
    { "arm-run-none", true, function(t) if t <= 14 then return "right" end return t == 15 and "right+jump" or "right" end },
    { "una-none", false, function(t) return t == 1 and "jump" or "" end },
    { "una-kick9", false, function(t) return t == 1 and "jump" or (t == 9 and "attack" or "") end },
    { "una-kick30", false, function(t) return t == 1 and "jump" or (t == 30 and "attack" or "") end },
    { "una-hop35", false, function(t) return t == 1 and "jump" or (t == 35 and "attack" or "") end },
  }
  local FOL = { "attack", "right+attack", "up+attack", "down+attack", "jump", "right+jump", "down+jump", "right+down+jump" }
  for _, pre in ipairs(PRE) do
    -- dry run: landing tick
    lab.reset(); park1()
    lab.place(0, { x = 700, facing = 1, sword = pre[2] }); G.run(10)
    local base = lab.save()
    local L
    local held = pre[1]:find("run") and "right" or ""
    G.run(80, function(t) return pre[3](t) end, nil, { each = function(t) if not L and t > 3 and lab.p(0).grounded then L = t end end })
    local seqs = {}
    lab.load(base)
    G.run(80, pre[3], nil, { each = function(t) if t >= L - 2 and t <= L + 30 then local s = C.sh(0); if seqs[#seqs] ~= s then seqs[#seqs + 1] = s; seqs[#seqs + 1] = t - L end end end })
    lab.note(("F %s: lands t%d; with nothing pressed after: %s"):format(pre[1], L, table.concat(seqs, " ")))
    for _, fol in ipairs(FOL) do
      local cells = {}
      for P = -10, 10 do
        lab.load(base)
        local out
        local before = {}
        G.run(L + 40, function(t)
          local s = pre[3](t)
          if t == L + P then s = G.join(s, fol) end
          -- directions are held from the press on (for run-based moves)
          if t > L + P and fol:find("right") then s = G.join(s, "right") end
          if held ~= "" and t <= L then s = G.join(s, held) end
          return s
        end, nil, { each = function(t)
          if t >= L and not out then
            local s = C.st(0)
            local air = not lab.p(0).grounded
            if s == "stab" or s == "throw" or s == "punch" or s == "kick" or s == "duck" or (s == "jump" and air and t > L) then
              out = ("%s%+d"):format(C.sh(0) .. (s == "duck" and (math.abs(lab.p(0).vx) > 1 and "sl" or "dk") or ""), t - L)
            end
          end
        end })
        cells[#cells + 1] = ("%+d:%s"):format(P, out or "-")
      end
      lab.note(("F %s | %s | %s"):format(pre[1], fol, table.concat(cells, " ")))
    end
  end
  ------------------------------------------------------------------ K kick follow-ups
  lab.section("K kick chains")
  for _, vic in ipairs({ "una", "mid", "hi" }) do
    for _, plan in ipairs({ "rejump", "runkick", "punch" }) do
      for _, react in ipairs({ "idle", "away", "guard" }) do
        local best = nil
        for P = -6, 12, 2 do for q = 3, 21, 3 do
          lab.reset()
          local pre1 = A.def(vic)
          lab.place(0, { x = 760, facing = 1, sword = false })
          lab.place(1, { x = 800, facing = -1, sword = vic ~= "una" })
          G.run(20, nil, pre1)
          local L, hits, hp0 = nil, {}, C.hp(1)
          local stunEnd, free1
          local cnt = 0
          local lastL
          G.run(240, function(t)
            local p = lab.p(0)
            local s = ""
            if t == 1 then return "jump+right" end
            if t == 15 then return "attack+right" end
            if not L and t > 3 and p.grounded then L = t end
            if not L then return "right" end
            if plan == "rejump" then
              if t == L + P then s = "jump+right" elseif t == L + P + q then s = "attack+right" elseif t > L + P then s = "right" end
            elseif plan == "runkick" then
              if t >= L + math.max(P, 0) then s = "right" end
              if t == L + math.max(P, 0) + q then s = "right+attack" end
            else
              if t == L + math.max(P, 0) then s = "attack" end
            end
            return s
          end, function(t)
            if C.st(1) == "stun" then return vic == "hi" and "up" or "" end
            if react == "away" then return "right+jump" elseif react == "guard" then return "up" end
            return vic == "hi" and "up" or ""
          end, { each = function(t)
            local h = C.hp(1)
            if h < hp0 then hits[#hits + 1] = ("%d@t%d"):format(hp0 - h, t); hp0 = h end
            if C.st(1) == "stun" then stunEnd = t end
            if C.dead(1) and not free1 then free1 = "dead@" .. t end
          end })
          if #hits >= 2 or free1 then
            local s = ("P=%+d q=%d hits %s stun_end t%s %s"):format(P, q, table.concat(hits, ","), tostring(stunEnd), free1 or "")
            if not best or #hits > best[1] then best = { #hits, s } end
          end
        end end
        lab.note(("K vic=%s plan=%s react=%s: %s"):format(vic, plan, react, best and best[2] or "no second hit"))
      end
    end
  end
  -- stun and push facts after one air kick: victim states per tick
  for _, vic in ipairs({ "una", "mid" }) do
    lab.reset()
    lab.place(0, { x = 760, facing = 1, sword = false })
    lab.place(1, { x = 800, facing = -1, sword = vic ~= "una" })
    G.run(20)
    local seq0, seq1 = {}, {}
    local th
    G.run(80, { { 1, 1, "jump+right" }, { 2, 14, "right" }, { 15, 15, "attack+right" } }, nil, { each = function(t)
      if not th and C.hp(1) < 100 then th = t end
      local a, b = C.sh(0) .. (lab.p(0).grounded and "" or "~"), C.sh(1) .. (lab.p(1).grounded and "" or "~")
      if seq0[#seq0 - 1] ~= a then seq0[#seq0 + 1] = a; seq0[#seq0 + 1] = t end
      if seq1[#seq1 - 1] ~= b then seq1[#seq1 + 1] = b; seq1[#seq1 + 1] = t end
    end })
    lab.note(("K one kick vs %s: hit t%s | p0 %s | p1 %s"):format(vic, tostring(th), table.concat(seq0, " "), table.concat(seq1, " ")))
  end
  ------------------------------------------------------------------ B after a blocked air fleche (high guard, gap 50, k19)
  lab.section("B blocked fleche")
  local blk_base
  do
    lab.reset()
    lab.place(0, { x = 750, facing = 1, sword = true })
    lab.place(1, { x = 800, facing = -1, sword = true })
    G.run(20, nil, "up")
  end
  local rowsP = lab.range(-6, 14, 2)
  local colsS = lab.range(-4, 20, 2)
  for _, fol in ipairs({ "attack", "up+attack", "down+attack", "left", "jump" }) do
    lab.table(("B after high-guard block of an air fleche: attacker %s at landing+P (rows) vs defender up+attack at landing+s (cols)"):format(fol), rowsP, colsS, function(P, s)
      lab.reset()
      lab.place(0, { x = 750, facing = 1, sword = true })
      lab.place(1, { x = 800, facing = -1, sword = true })
      G.run(20, nil, "up")
      local L = 37
      local c = G.trial(110, function(t)
        local x = ""
        if t == 1 then x = "jump" end
        if t <= 36 then x = G.join(x, "right") end
        if t == 19 then x = G.join(x, "attack") end
        if t == L + P then x = G.join(x, fol) end
        if fol == "left" and t > L + P then x = G.join(x, "left") end
        return x
      end, function(t) if t == L + s then return "up+attack" end return "up" end)
      return c
    end, { corner = "P" })
  end
  ------------------------------------------------------------------ X cross-up
  lab.section("X cross-up")
  for _, def in ipairs({ "mid", "hi", "una" }) do
    lab.table(("X cross-up: run 12, jump over p1 (gap ~30), hold left from apex; p0 left+attack at landing+P (rows) vs p1 right+attack at landing+r (cols), p1 %s"):format(def),
      lab.range(-4, 12, 2), { "none", -4, -2, 0, 2, 4, 6, 8, 10 }, function(P, r)
      lab.reset()
      local pre1 = A.def(def)
      lab.place(0, { x = 740, facing = 1, sword = true })
      lab.place(1, { x = 800, facing = -1, sword = def ~= "una" })
      G.run(20, nil, pre1)
      local L
      local c = G.trial(140, function(t)
        local p = lab.p(0)
        if not L and t > 15 and p.grounded then L = t end
        local x
        if t < 13 then x = "right" elseif t == 13 then x = "right+jump" elseif t < 13 + 19 then x = "right" else x = "left" end
        if L then x = "" end
        if L and t == L + P then x = "left+attack" end
        return x
      end, function(t)
        local base = def == "hi" and "up" or ""
        if r ~= "none" and L and t == L + r then return G.join(base, "right+attack") end
        return base
      end)
      return c
    end, { corner = "P" })
  end
  ------------------------------------------------------------------ E empty jump into a low stab
  lab.section("E empty jump low")
  for _, def in ipairs({ "hi", "mid", "lo", "una", "duck" }) do
    lab.table(("E empty jump then down+attack at landing+P (cols) by gap (rows), p1 %s"):format(def), lab.range(40, 88, 6), lab.range(-2, 10, 1), function(gap, P)
      lab.reset()
      local pre1, in1 = A.def(def)
      lab.place(0, { x = 700, facing = 1, sword = true })
      lab.place(1, { x = 700 + gap, facing = -1, sword = def ~= "una" })
      G.run(20, nil, pre1)
      local c = G.trial(100, function(t)
        local x = t == 1 and "jump" or ""
        if t <= 36 then x = G.join(x, "right") end
        if t == 37 + P then x = G.join(x, "down+attack") end
        return x
      end, in1)
      return c
    end, { corner = "gap" })
  end
end
