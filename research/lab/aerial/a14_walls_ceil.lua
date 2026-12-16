-- a14: aerial attacks (A) off a wall: cling attack, wall jumps 1/2/3 (count poked), slide; (B) jump-ins under
-- ceilings with 1, 2, 3 free tiles; (C) drops into a shaft 1-3 tiles wide onto a victim at the bottom.
-- map: maps/blank24
return function(lab)
  local G, C, A = lab.include("common3").setup(lab)
  local FY = G.FY
  local function atkinput(atk, rel, k)
    if atk == "fleche" or atk == "kick" then return rel == k and "attack" or ""
    elseif atk == "flup" then return rel == k and "attack+up" or ""
    elseif atk == "fldn" then return rel == k and "attack+down" or ""
    elseif atk == "throw" then return (rel >= k and rel < k + 16) and "attack" or "" end
    return ""
  end
  ------------------------------------------------------------------ A walls
  local DS = lab.range(16, 112, 8)
  local KS = lab.range(1, 25, 2)
  local function wall_table(launch, atk, vic)
    lab.table(("A wall launch=%s atk=%s vic=%s (rows D = p1.x - wall face, cols k after the launch tick)"):format(launch, atk, vic), DS, KS, function(D, k)
      lab.reset()
      G.wall(10, 11, 12)
      local pre1, in1 = A.def(vic)
      local armed = atk ~= "kick"
      lab.place(0, { x = 722, facing = -1, sword = armed })
      lab.place(1, { x = 720 + D, facing = -1, sword = vic ~= "una" })
      G.run(40, { { 1, 1, "jump" }, { 1, 40, "left" } }, pre1)
      if launch == "wj2" then lab.poke(0, 0x90, "u8", 1) elseif launch == "wj3" then lab.poke(0, 0x90, "u8", 2) end
      local landed
      local slide = launch == "slide"
      if slide then lab.poke(0, 0x90, "u8", 2); G.run(10, "left", in1) end -- count 2 slide for 10 ticks (0.75 px/t)
      local c = G.trial(110, function(t)
        local p = lab.p(0)
        if t > 2 and p.grounded then landed = landed or t end
        local s = ""
        if launch == "cling" or slide then
          s = atkinput(atk, t, k) -- attack straight out of the hang/slide; k=1 is the first tick
          if atk == "none" and t == 1 then s = "right" end
          if not landed and t > k then s = G.join(s, "right") end
        else
          if t == 1 then s = "jump" end
          s = G.join(s, atkinput(atk, t, k))
          if not landed then s = G.join(s, "right") end
        end
        return s
      end, in1, { stop = function(t) return landed and t > landed + 30 end })
      return c
    end, { corner = "D" })
  end
  for _, launch in ipairs({ "cling", "wj1", "wj2", "wj3", "slide" }) do
    for _, atk in ipairs({ "none", "fleche", "kick", "throw", "fldn" }) do
      if not ((launch == "cling" or launch == "slide") and atk == "none") then
        for _, vic in ipairs({ "mid", "hi", "lo", "una" }) do wall_table(launch, atk, vic) end
      end
    end
  end
  ------------------------------------------------------------------ B ceilings
  local GAPS = lab.range(20, 80, 6)
  local KB = lab.range(1, 27, 2)
  for _, ch in ipairs({ 1, 2, 3 }) do
    -- a jump trace under the ceiling
    lab.reset(); G.ceil(0, 32, ch)
    lab.place(0, { x = 700, facing = 1, sword = true }); lab.place(1, { x = 1000, sword = false }); G.run(10)
    local top, land = 1e9, nil
    G.run(60, { { 1, 1, "jump" } }, nil, { each = function(t) local p = lab.p(0); top = math.min(top, p.y); if t > 2 and p.grounded and not land then land = t end end })
    lab.note(("B ceiling %d tiles: standing jump apex %.2f, lands t%s"):format(ch, FY - top, tostring(land)))
    for _, atk in ipairs({ "none", "fleche", "kick", "throw" }) do
      for _, vic in ipairs({ "mid", "hi", "una" }) do
        lab.table(("B ceiling=%d atk=%s vic=%s (rows gap, cols k; standing jump toward)"):format(ch, atk, vic), GAPS, KB, function(gap, k)
          lab.reset(); G.ceil(0, 32, ch)
          local pre1, in1 = A.def(vic)
          lab.place(0, { x = 700, facing = 1, sword = atk ~= "kick" })
          lab.place(1, { x = 700 + gap, facing = -1, sword = vic ~= "una" })
          G.run(20, nil, pre1)
          local landed
          local c = G.trial(90, function(t)
            local p = lab.p(0)
            if t > 2 and p.grounded then landed = landed or t end
            local s = t == 1 and "jump" or ""
            if not landed then s = G.join(s, "right") end
            return G.join(s, atkinput(atk, t, k))
          end, in1, { stop = function(t) return landed and t > landed + 30 end })
          return c
        end, { corner = "gap" })
      end
    end
  end
  ------------------------------------------------------------------ C shafts
  for _, w in ipairs({ 1, 2, 3 }) do
    for _, atk in ipairs({ "none", "fleche", "kick", "fldn" }) do
      for _, vic in ipairs({ "mid", "hi", "una" }) do
        local DX = {}
        for d = -(16 * w) + 4, 16 * w - 4, 4 do DX[#DX + 1] = d end
        lab.table(("C shaft w=%d atk=%s vic=%s (rows dx = p0.x - p1.x at the drop, cols k after the drop; drop 80 px)"):format(w, atk, vic), DX, lab.range(1, 31, 3), function(dx, k)
          lab.reset()
          -- shaft: walls cols 14 and 15+w, 6 tiles high; floor between
          G.wall(13, 14, 6); G.wall(15 + w, 16 + w, 6)
          local x0, x1 = G.cx(15), G.cx(15 + w)
          local mid = (x0 + x1) / 2
          local pre1, in1 = A.def(vic)
          local px = math.max(x0 + 2, math.min(x1 - 2, mid + 2))
          lab.place(1, { x = px, facing = -1, sword = vic ~= "una" })
          lab.place(0, { x = 1000, facing = 1, sword = atk ~= "kick" })
          G.run(20, nil, pre1)
          local qx = math.max(x0 + 1, math.min(x1 - 1, px + dx))
          lab.place(0, { x = qx, y = FY - 80, vx = 0, vy = 0, facing = qx < px and 1 or -1 })
          local landed
          local c = G.trial(90, function(t)
            local p = lab.p(0)
            if t > 2 and p.grounded then landed = landed or t end
            return atkinput(atk, t, k)
          end, in1, { stop = function(t) return landed and t > landed + 30 end })
          return c
        end, { corner = "dx" })
      end
    end
  end
end
