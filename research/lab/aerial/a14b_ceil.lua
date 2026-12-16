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
  ------------------------------------------------------------------ B ceilings
  local GAPS = lab.range(20, 80, 6)
  local KB = lab.range(1, 27, 2)
  for _, ch in ipairs({ 1, 2, 3 }) do
    -- a jump trace under the ceiling
    lab.reset(); G.ceil(0, 32, ch)
    lab.place(0, { x = 700, from_y = 345, facing = 1, sword = true }); lab.place(1, { x = 1000, from_y = 345, sword = false }); G.run(10)
    local top, land = 1e9, nil
    G.run(60, { { 1, 1, "jump" } }, nil, { each = function(t) local p = lab.p(0); top = math.min(top, p.y); if t > 2 and p.grounded and not land then land = t end end })
    lab.note(("B ceiling %d tiles: standing jump apex %.2f, lands t%s"):format(ch, FY - top, tostring(land)))
    for _, atk in ipairs({ "none", "fleche", "kick", "throw" }) do
      for _, vic in ipairs({ "mid", "hi", "una" }) do
        lab.table(("B ceiling=%d atk=%s vic=%s (rows gap, cols k; standing jump toward)"):format(ch, atk, vic), GAPS, KB, function(gap, k)
          lab.reset(); G.ceil(0, 32, ch)
          local pre1, in1 = A.def(vic)
          lab.place(0, { x = 700, from_y = 345, facing = 1, sword = atk ~= "kick" })
          lab.place(1, { x = 700 + gap, from_y = 345, facing = -1, sword = vic ~= "una" })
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

  -- double kick in a 1-tile shaft: trace
  lab.section("D shaft kick trace")
  lab.reset(); G.wall(13, 14, 6); G.wall(16, 17, 6)
  lab.place(1, { x = G.cx(15) + 10, facing = -1, sword = false })
  lab.place(0, { x = 1000, sword = false }); G.run(20)
  lab.place(0, { x = G.cx(15) + 6, y = FY - 80, vx = 0, vy = 0, facing = 1 })
  G.run(60, { { 10, 10, "attack" } }, nil, { each = function(t) lab.note(("t%d p0 %s x%.2f y%.2f vx%.2f vy%.2f fl%x | p1 %s x%.2f hp%d"):format(t, C.sh(0), lab.p(0).x, lab.p(0).y, lab.p(0).vx, lab.p(0).vy, C.flags(0), C.sh(1), lab.p(1).x, C.hp(1))) end })
end
