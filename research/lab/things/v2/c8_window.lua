-- c8 (map window): which throws pass the one-tile hole (x 880..896, h 16..32) and kill an unarmed target behind it.
local T, F
local AIMS = { N = 0, U1 = -1, U2 = -2, U3 = -3, U4 = -4, U = -15, D1 = 1, D2 = 2, D3 = 3, D4 = 4, D = 15 }
local ORDER = { "N", "U1", "U2", "U3", "U4", "U", "D1", "D2", "D3", "D4", "D" }
return function(lab)
  T = lab.include("tl"); F = T.F
  local STATES = { { "stand", 12, "s" }, { "sjump2", 2, "j" }, { "sjump6", 6, "j" }, { "sjump10", 10, "j" }, { "sjump14", 14, "j" }, { "sjump18", 18, "j" }, { "run", 21, "r" } }
  for _, tx in ipairs({ 920, 960 }) do
    for _, st in ipairs(STATES) do
      for _, a in ipairs(ORDER) do
        local hits = {}
        for x0 = 600, 860, 4 do
          lab.reset()
          lab.place(1, { x = tx, facing = -1, sword = false })
          lab.place(0, { x = (st[3] == "r") and (x0 - 30) or x0, facing = 1, sword = true })
          T.clear_swords(lab); lab.run(10, nil, nil, { log = false })
          local P = st[2]
          local s = {}
          if st[3] == "s" then s[#s + 1] = { P - 1, P + 14, "right" } elseif st[3] == "r" then s[#s + 1] = { 1, P + 14, "right" } else s[#s + 1] = { 1, 1, "jump" } end
          s[#s + 1] = { P, P + 19, "attack" }
          local n = AIMS[a]
          if n ~= 0 then s[#s + 1] = { P + 15 - math.min(math.abs(n), 15), P + 14, n < 0 and "up" or "down" } end
          local dead
          lab.run(P + 200, s, nil, { log = false, each = function(t) if lab.p(1).dead and not dead then dead = t - P end end,
            stop = function() return dead ~= nil or lab.p(0).dead end })
          if dead and not lab.p(0).dead then hits[#hits + 1] = F("%d(%d)", x0, dead) end
        end
        if #hits > 0 then lab.note(F("W target %d %s %s: thrower x (kill tick from press): %s", tx, st[1], a, table.concat(hits, " "))) end
      end
    end
  end
end
