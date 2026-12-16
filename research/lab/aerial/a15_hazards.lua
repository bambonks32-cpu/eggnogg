-- a15: aerial hits next to hazards (run with ENV=hazards and ENV=pits).
-- (P) push of each aerial result on flat floor; (R) ring-out: victim e px from a hazard edge, attacker jumps in from
-- the safe side with an air kick / air fleche / head bounce; (O) attacking across a pit (attacker over the pit).
return function(lab)
  local G, C, A = lab.include("common3").setup(lab)
  local env = lab.env.name
  local S = lab.spots
  local FY = 143.85
  local function cause(i)
    local p = lab.p(i)
    return p.y > 150 and "fell" or "hit"
  end
  ------------------------------------------------------------------ P push on flat floor
  if env == "hazards" then
    lab.section("P push")
    for _, cfg in ipairs({ { "kick", false, false, "una" }, { "kick", false, true, "mid" }, { "kick", false, true, "hi" },
      { "fleche", true, true, "hi" }, { "fleche", true, true, "mid" }, { "none", false, false, "una" } }) do
      for _, gap in ipairs({ 24, 32, 40, 48 }) do
        for _, k in ipairs({ 9, 15, 21, 27 }) do
          lab.reset()
          local pre1, in1 = A.def(cfg[4])
          lab.place(0, { x = 760 - gap, facing = 1, sword = cfg[2] })
          lab.place(1, { x = 800, facing = -1, sword = cfg[3] })
          G.run(20, nil, pre1)
          local x1 = lab.p(1).x
          local landed
          local c, info = G.trial(90, function(t)
            if t > 2 and lab.p(0).grounded then landed = landed or t end
            local s = t == 1 and "jump" or ""
            if not landed then s = G.join(s, "right") end
            if cfg[1] ~= "none" and t == k then s = G.join(s, "attack") end
            return s
          end, in1)
          if c ~= "." then lab.note(("P %s armed1=%s %s gap=%d k=%d: %s victim moved %.1f px (vx peak?)"):format(cfg[1], tostring(cfg[3]), cfg[4], gap, k, c, lab.p(1).x - x1)) end
        end
      end
    end
  end
  ------------------------------------------------------------------ R ring-out
  local function ringout(name, edge, side, opts)
    -- side = -1: hazard to the left of the victim (attacker comes from the right); +1: hazard to the right
    for _, atk in ipairs({ "kick", "fleche", "none" }) do
      for _, vic in ipairs({ "una", "mid" }) do
        local rows = lab.range(0, 32, 4)
        lab.table(("R %s atk=%s vic=%s (rows e = victim distance from the edge, cols gap/k)"):format(name, atk, vic), rows,
          { "32/13", "32/17", "40/13", "40/17", "40/21", "48/17", "48/21", "48/25", "56/21", "56/25" }, function(e, gk)
          local gap, k = gk:match("(%d+)/(%d+)"); gap, k = tonumber(gap), tonumber(k)
          lab.reset()
          local vx = edge - side * e
          local pre1, in1 = A.def(vic)
          lab.place(1, { x = vx, facing = side, sword = vic ~= "una" })
          lab.place(0, { x = vx - side * gap, facing = -side, sword = atk == "fleche" })
          G.run(20, nil, pre1)
          local dir = side > 0 and "right" or "left"
          local landed
          local litmine
          local c, info = G.trial(160, function(t)
            if t > 2 and lab.p(0).grounded then landed = landed or t end
            local s = t == 1 and "jump" or ""
            if not landed then s = G.join(s, dir) end
            if atk ~= "none" and t == k then s = G.join(s, "attack") end
            return s
          end, in1, { each = function(t)
            for _, th in ipairs(lab.things()) do if th.type == 4 then litmine = litmine or t end end
          end })
          local tag = ""
          if info.d1 then tag = tag .. (lab.p(1).y > 150 and "f" or "") end
          if info.d0 then tag = tag .. (lab.p(0).y > 150 and "F" or "") end
          if litmine then tag = tag .. "m" end
          return c .. tag
        end, { corner = "e" })
      end
    end
  end
  if env == "pits" then
    ringout("pit4 right edge", S.pit4.x1, -1)
    ringout("pit6 left edge", S.pit6.x0, 1)
  elseif env == "hazards" then
    ringout("water left edge", S.water.x0, 1)
    ringout("spikes left edge", S.spikes.x0, 1)
    ringout("mine right edge", S.mine.on.x + 8, -1)
  end
  ------------------------------------------------------------------ O over a pit
  if env == "pits" then
    -- victim on the left side of pit4 (floor x 528..576); attacker runs from the right and jumps over the pit
    for _, atk in ipairs({ "none", "fleche", "kick" }) do
      for _, vic in ipairs({ "mid", "hi", "una", "stabhi" }) do
        lab.table(("O over pit4 atk=%s vic=%s (rows victim x, cols k after the jump; run from 700, jump at x<=650)"):format(atk, vic),
          { 548, 556, 564, 572 }, lab.range(1, 33, 4), function(vx, k)
          lab.reset()
          local pre1, in1 = A.def(vic, { s = 18 })
          lab.place(1, { x = vx, facing = 1, sword = vic ~= "una" })
          lab.place(0, { x = 700, facing = -1, sword = atk ~= "kick" })
          G.run(20, nil, pre1)
          local J, landed
          local c, info = G.trial(140, function(t)
            local p = lab.p(0)
            if not J and p.x <= 650 then J = t end
            if J and t > J + 2 and p.grounded then landed = landed or t end
            local s = landed and "" or "left"
            if J == t then s = G.join(s, "jump") end
            if J and atk ~= "none" and t == J + k - 1 then s = G.join(s, "attack") end
            return s
          end, in1)
          return c .. ((info.d0 and lab.p(0).y > 150) and "F" or "")
        end, { corner = "vx" })
      end
    end
  end
end
