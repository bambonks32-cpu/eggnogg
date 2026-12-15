-- a10: close-range air throws (attack held >= 15 ticks in the air) and jump-over throws from behind
return function(lab)
  local C = lab.include("common"); C.setup(lab)
  local A = lab.include("common2"); A.setup(lab, C)
  local GAPS = lab.range(14, 74, 6)
  local KS = { 1, 3, 5, 7, 9, 11, 13, 15, 17, 19, 21 }
  for _, aim in ipairs({ "", "down", "up" }) do
    for _, def in ipairs({ "mid", "hi", "lo", "duck", "una" }) do
      lab.table(("air throw, aim '%s', p1 %s (rows gap, cols press tick; held 16 ticks; p0 drifts toward)"):format(aim, def), GAPS, KS, function(gap, k)
        local pre1, in1 = A.def(def)
        lab.reset()
        lab.place(0, { x = 700, facing = 1, sword = true })
        lab.place(1, { x = 700 + gap, facing = -1, sword = def ~= "una" })
        lab.run(30, nil, pre1, { log = false })
        local landed
        local c, info = A.trial(90, function(t)
          local s = (t <= 2 or not lab.p(0).grounded) and not landed and "right" or ""
          if t > 2 and lab.p(0).grounded then landed = landed or t end
          if t >= 2 and aim ~= "" then s = s .. "+" .. aim end
          if t == 1 then s = s .. "+jump" end
          if t >= 1 + k and t < 1 + k + 16 then s = s .. "+attack" end
          return s
        end, in1, { stop = function(t) return landed and t > landed + 30 end })
        return c:gsub("D", "")
      end, { corner = "gap" })
    end
  end
  -- jump-over: p0 runs and jumps over p1 (close), holds back (left) after passing to turn, attack held at k
  for _, def in ipairs({ "mid", "hi", "una", "duck" }) do
    for _, hold in ipairs({ 16, 3 }) do
      lab.table(("jump-over then turn (hold left from tick T) and attack held %d at k: p1 %s (rows T, cols k)"):format(hold, def), { 10, 14, 18, 22, 26 }, lab.range(12, 34, 2), function(T, k)
        local pre1, in1 = A.def(def)
        lab.reset()
        lab.place(0, { x = 740, facing = 1, sword = true })
        lab.place(1, { x = 800, facing = -1, sword = def ~= "una" })
        lab.run(30, nil, pre1, { log = false })
        -- run 12 ticks then jump at gap ~ 30
        local landed
        local c = A.trial(110, function(t)
          local J = 13
          local s
          if t < J + T then s = "right" else s = "left" end
          if landed then s = "" end
          if t > J + 1 and lab.p(0).grounded then landed = landed or t end
          if t == J then s = s .. "+jump" end
          if t >= J + k and t < J + k + hold then s = s .. "+attack" end
          return s
        end, in1, { stop = function(t) return landed and t > landed + 30 end })
        return c:gsub("D", "")
      end, { corner = "T" })
    end
  end
end
