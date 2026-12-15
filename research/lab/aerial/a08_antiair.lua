-- a08: anti-air. Fixed jump-ins by p0; p1 reacts at tick s (relative to p0's jump press = tick 1).
return function(lab)
  local C = lab.include("common"); C.setup(lab)
  local A = lab.include("common2"); A.setup(lab, C)
  local JI = {
    { "A1 armed stand jump gap50, air fleche k19", true, 50, 0, 19 },
    { "A2 armed stand jump gap44, air fleche k21", true, 44, 0, 21 },
    { "A3 armed stand jump gap50, no attack (passive tip)", true, 50, 0, nil },
    { "A4 armed run jump gap~47, air fleche k19", true, 38, 14, 19 },
    { "U1 unarmed stand jump gap44, kick k15", false, 44, 0, 15 },
    { "U2 unarmed stand jump gap50, kick k21", false, 50, 0, 21 },
    { "U3 unarmed stand jump gap40, no attack (head bounce)", false, 40, 0, nil },
  }
  local REA_ARMED = {
    { "none", function(t, s) return nil end },
    { "stab mid", function(t, s) return t == s and "attack" or nil end },
    { "stab hi(up from s-5)", function(t, s) if t >= s - 5 then return t == s and "up+attack" or "up" end end },
    { "stab lo(down from s-5)", function(t, s) if t >= s - 5 then return t == s and "down+attack" or "down" end end },
    { "guard hi from s", function(t, s) return t >= s and "up" or nil end },
    { "guard lo from s", function(t, s) return t >= s and "down" or nil end },
    { "duck at s", function(t, s) if t >= s then return t == s and "down+jump" or "down" end end },
    { "walk back from s", function(t, s) return t >= s and "right" or nil end },
    { "walk fwd from s", function(t, s) return t >= s and "left" or nil end },
    { "jump at s", function(t, s) return t == s and "jump" or nil end },
    { "jump fwd at s", function(t, s) if t >= s then return t == s and "left+jump" or "left" end end },
    { "jump+fleche at s,s+6", function(t, s) if t == s then return "jump" elseif t == s + 6 then return "attack" end end },
  }
  local REA_UNARMED = {
    { "none", function(t, s) return nil end },
    { "attack (punch/kick)", function(t, s) return t == s and "attack" or nil end },
    { "duck at s", function(t, s) if t >= s then return t == s and "down+jump" or "down" end end },
    { "walk back from s", function(t, s) return t >= s and "right" or nil end },
    { "walk fwd from s", function(t, s) return t >= s and "left" or nil end },
    { "jump at s", function(t, s) return t == s and "jump" or nil end },
    { "jump+kick at s,s+6", function(t, s) if t == s then return "jump" elseif t == s + 6 then return "attack" end end },
  }
  local SS = lab.range(-4, 40, 2)
  for _, ji in ipairs(JI) do
    for _, darm in ipairs({ true, false }) do
      local REA = darm and REA_ARMED or REA_UNARMED
      local names = {}
      for i, r in ipairs(REA) do names[i] = i end
      lab.table(("%s vs %s defender reacting at tick s (rows: reaction)"):format(ji[1], darm and "ARMED" or "UNARMED"), names, SS, function(ri, s)
        local rea = REA[ri]
        lab.reset()
        local back = (ji[4] > 0) and (ji[2] and 20.5 or 23.5) or 0
        lab.place(0, { x = 700 - back, facing = 1, sword = ji[2] })
        lab.place(1, { x = 700 + ji[3], facing = -1, sword = darm })
        local off = 10 -- defender reactions can start before the jump (s < 1)
        lab.run(30 - off, nil, nil, { log = false })
        local J = ji[4] + 1 + off
        local landed
        local function i0(t)
          if t <= off then return nil end
          local s = (t <= J + 1 or not lab.p(0).grounded) and not landed and "right" or ""
          if t > J + 1 and lab.p(0).grounded then landed = landed or t end
          if t == J then s = s .. "+jump" end
          if ji[5] and t == J + ji[5] then s = s .. "+attack" end
          return s
        end
        local function i1(t) return rea[2](t - J + 1, s) end
        local c, info = A.trial(J + 75, i0, i1, { stop = function(t) return landed and t > landed + 15 end })
        return c
      end, { corner = "rea" })
      local leg = {}
      for i, r in ipairs(REA) do leg[#leg + 1] = i .. "=" .. r[1] end
      lab.note("rows: " .. table.concat(leg, ", "))
    end
  end
end
