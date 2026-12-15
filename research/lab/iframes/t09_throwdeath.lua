-- ENV=flat. Does a sword thrown before death still kill? Thrown sword vs stab trades.
return function(lab)
  local C = lab.include("common"); C.init(lab)
  local function lethal(x, y, vx, vy, owner)
    local s = lab.spawn_sword(x, y, vx, vy, owner or 0)
    lab.poke(s, 0x89, "u8", 0)
    return s
  end
  local THROW = { { 1, 40, "left" }, { 10, 40, "attack" } }   -- run 9 ticks then hold attack: release ~15 ticks later

  -- reference: p1 throws at unarmed p0, nobody interferes
  for _, gap in ipairs({ 100, 140, 180 }) do
    C.duel(gap, false, true, 650)
    local rel
    local r = C.trial(90, nil, THROW, { each = function(t)
      if not rel then for _, th in ipairs(lab.things()) do if th.type == 2 then rel = t end end end end })
    lab.note(("REF gap %d: release t%s, %s"):format(gap, tostring(rel), C.out(r)))
  end
  -- p1 killed k ticks after release (lab.kill and a loose sword), p0 unarmed standing
  for _, how in ipairs({ "kill", "sword" }) do
    for _, k in ipairs({ -3, -1, 0, 1, 3 }) do
      C.duel(140, false, true, 650)
      local rel, done
      local r = C.trial(90, nil, THROW, { each = function(t)
        if not rel then for _, th in ipairs(lab.things()) do if th.type == 2 then rel = t end end end
        local trigger = (rel and t == rel + k) or (k < 0 and lab.peek(1, 0x158, "u32") == 0x427000 and lab.peek(1, 0x89, "u8") == 15 - k)
        if not done and trigger then
          done = t
          if how == "kill" then lab.kill(1) else local p = lab.p(1); lethal(p.x + 3, p.y - 4, -1, -0.075, 0) end
        end
      end })
      lab.note(("POST %s p1 at release%+d (killed at t%s, release t%s): %s"):format(how, k, tostring(done), tostring(rel), C.out(r)))
    end
  end
  -- p0 armed stabs p1 who is throwing: sweep p0 press tick; gap so that p1 comes into range
  for _, gap in ipairs({ 60, 80 }) do
    local line = {}
    for d = 1, 30 do
      C.duel(gap, true, true, 700)
      local r = C.trial(90, { { 1, 60, "up" }, { d, d, "attack" } }, THROW)
      line[#line + 1] = ("%d:%s"):format(d, C.cell(r))
    end
    lab.note(("STAB vs THROWER gap %d (p0 high stab at d): %s"):format(gap, table.concat(line, " ")))
  end
end
