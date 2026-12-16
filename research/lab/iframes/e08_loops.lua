-- Session 2: loops, true combos, punishes, jump counter. Run on geo_wall (wall face x 1472; open floor to the left).
-- L: corner kick loop (victim back to the wall) and the same in the open, vs 9 victim strategies.
-- M: air kick -> hop kick chain in the open.
-- P: punish after blocking a stab (defender changes height and stabs at contact+k).
-- J: jump counter against a stab (defender jumps j ticks after the stab press).
return function(lab)
  local C = lab.include("c2"); C.init(lab)
  local WF = 1472

  local STRAT = {
    { "passive", function(t) return nil end },
    { "hold up", function(t) return "up" end },
    { "hold down", function(t) return "down" end },
    { "mash jump", function(t) return (t % 2 == 0) and "jump" or nil end },
    { "mash attack", function(t) return (t % 2 == 0) and "attack" or nil end },
    { "mash up+atk", function(t) return (t % 2 == 0) and "up+attack" or "up" end },
    { "hold toward", function(t) return "left" end },
    { "mash jump twd", function(t) return (t % 2 == 0) and "jump+left" or "left" end },
    { "mash duck", function(t) return (t % 2 == 0) and "down+jump" or "down" end },
  }

  -- L: attacker p0 unarmed at gap 28 from victim p1; opener up-kick on t1, then the loop policy
  lab.section("L loops")
  local POL = {
    { "mash atk up", function(t) return (t % 2 == 1) and "up+attack" or "up" end },
    { "mash atk mid", function(t) return (t % 2 == 1) and "attack" or nil end },
    { "mash atk down", function(t) return (t % 2 == 1) and "down+attack" or "down" end },
    { "mash hop", function(t) return (t % 2 == 1) and "right+attack" or "right" end },
    { "alt up/down 24", function(t) local c = math.floor((t - 1) / 24) % 2; local a = c == 0 and "up" or "down"; if (t - 1) % 24 == 0 then return a .. "+attack" end return a end },
  }
  for _, where in ipairs({ "corner", "open" }) do
    for _, pol in ipairs(POL) do
      local cells = {}
      for _, st in ipairs(STRAT) do
        lab.reset()
        local vx = where == "corner" and (WF - 5) or 1300
        C.put(1, vx, -1, false); C.put(0, vx - 28, 1, false)
        lab.run(22, "up", nil, { log = false })
        local hits, kill, first = 0, nil, nil
        local ahit = 0
        local p1 = C.hp(1); local p0 = C.hp(0)
        lab.run(400, function(t) if t == 1 then return "up+attack" end return pol[2](t) end,
          function(t) if t <= 6 then return nil end return st[2](t) end,
          { log = false, stop = function() return lab.p(1).dead or lab.p(0).dead end, each = function(t)
            if C.hp(1) < p1 then hits = hits + 1 end; p1 = C.hp(1)
            if C.hp(0) < p0 then ahit = ahit + 1 end; p0 = C.hp(0)
            if lab.p(1).dead and not kill then kill = t end
          end })
        cells[#cells + 1] = ("%s:%s/%d%s"):format(st[1], kill and ("K" .. kill) or ("hp" .. C.hp(1)), hits, ahit > 0 and ("!a" .. ahit) or "")
      end
      lab.note(("L %-6s | %-14s | %s"):format(where, pol[1], table.concat(cells, "  ")))
    end
  end

  -- M: air kick then hop kick (open floor); hop press at landing+d; victim strategies
  lab.section("M air kick -> hop")
  for _, d in ipairs({ 0, 2, 4, 6, 8, 10, 12 }) do
    local cells = {}
    for _, st in ipairs(STRAT) do
      lab.reset()
      C.put(1, 1300, -1, false); C.put(0, 1256, 1, false)
      lab.run(22, nil, nil, { log = false })
      local land, hit1, hits, kill = nil, nil, 0, nil
      local p1 = C.hp(1)
      local wasair = false
      lab.run(200, function(t, l)
        if t == 1 then return "jump+right" end
        if t == 15 then return "right+attack" end
        if land and t >= land + d - 6 then
          if t == land + d then return "right+attack" end
          if t > land + d and (t - land - d) % 2 == 0 then return "right+attack" end
          return "right"
        end
        return t < 15 and "right" or nil
      end, function(t) if not hit1 or t <= hit1 then return nil end return st[2](t) end,
      { log = false, stop = function() return lab.p(1).dead end, each = function(t, l)
        if C.hp(1) < p1 then hits = hits + 1; hit1 = hit1 or t end; p1 = C.hp(1)
        local g = lab.p(0).grounded
        if t > 5 and g and not land then land = t end
        if lab.p(1).dead and not kill then kill = t end
      end })
      cells[#cells + 1] = ("%s:%s/%d"):format(st[1], kill and ("K" .. kill) or ("hp" .. C.hp(1)), hits)
    end
    lab.note(("M d=%-2d | %s"):format(d, table.concat(cells, "  ")))
  end

  -- P: punish after blocking a mid stab. Defender p1 (mid guard) answers: guard to H or L held from contact+k-5..,
  -- stab at contact+k; or a jump stab; attacker passive after its stab.
  lab.section("P punish blocked stab")
  for _, gap in ipairs({ 20, 26, 30, 36, 40 }) do
    for _, ans in ipairs({ "stab L", "stab H", "stab M", "walk L", "jstab", "low after 5", "fleche back" }) do
      local chars = {}
      for k = 0, 30 do
        lab.reset()
        C.put(0, 1300, 1, true); C.put(1, 1300 + gap, -1, true)
        lab.run(22, nil, nil, { log = false })
        local contact
        local iv = function(t, l)
          if not contact then return nil end
          local tk = contact + k
          if ans == "stab L" then if t >= tk - 5 then return (t == tk) and "down+attack" or "down" end
          elseif ans == "stab H" then if t >= tk - 5 then return (t == tk) and "up+attack" or "up" end
          elseif ans == "stab M" then if t == tk then return "attack" end
          elseif ans == "walk L" then if t >= tk then return "down+left" end
          elseif ans == "jstab" then if t == tk then return "jump+left" elseif t > tk and t < tk + 40 then return (t == tk + 8) and "left+attack" or "left" end
          elseif ans == "low after 5" then if t >= contact then if t == tk + 5 then return "down+attack" end return "down" end
          elseif ans == "fleche back" then if t >= tk then return "right" end end
          return nil
        end
        local ch, r = C.trial(80, 0, 1, { { 1, 1, "attack" } }, iv, { each = function(t, l, rr)
          if not contact and C.recoil(1) < 0 then contact = t end end })
        chars[#chars + 1] = ch
      end
      lab.note(("P gap %d | %-11s | k0..30 after block | %s"):format(gap, ans, table.concat(chars)))
    end
  end

  -- J: jump counter. Attacker p0 stabs (M/H/L) at t1 from gap g; defender p1 jumps at t1+j (up / toward / away), guard held
  lab.section("J jump counter")
  for _, sa in ipairs({ { "M", nil }, { "H", "up" }, { "L", "down" } }) do
    for _, jd in ipairs({ "up", "toward", "away" }) do
      for _, gd in ipairs({ { "mid", nil }, { "high", "up" }, { "low", "down" } }) do
        local rows = {}
        for gap = 20, 44, 4 do
          local chars = {}
          for j = -4, 8 do
            lab.reset()
            C.put(0, 1300, 1, true); C.put(1, 1300 + gap, -1, true)
            lab.run(22, sa[2], gd[2], { log = false })
            local ia = function(t) local s = sa[2]; if t == 5 then return s and (s .. "+attack") or "attack" end return s end
            local dir = jd == "toward" and "left" or (jd == "away" and "right" or nil)
            local iv = function(t)
              local s = {}
              if gd[2] then s[#s + 1] = gd[2] end
              if t == 5 + j then s[#s + 1] = "jump" end
              if dir and t >= 5 + j then s[#s + 1] = dir end
              return #s > 0 and table.concat(s, "+") or nil
            end
            local ch = C.trial(70, 0, 1, ia, iv)
            chars[#chars + 1] = ch
          end
          rows[#rows + 1] = ("%d:%s"):format(gap, table.concat(chars))
        end
        lab.note(("J stab %s | jump %-6s guard %-4s | j-4..8 per gap | %s"):format(sa[1], jd, gd[1], table.concat(rows, " ")))
      end
    end
  end
end
