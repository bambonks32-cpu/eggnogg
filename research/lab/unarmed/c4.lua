-- c4: knock / push an unarmed victim into hazards on map uhzA (wall behind the mine) or uhzB (no wall)
local FEAT = (os.getenv and false) or {
  { "spikepit", 672, -1 }, -- victim right of the spike pit, pushed left
  { "water", 992, -1 },
  { "ball", 911, -1 },     -- spike ball centre 904, kill |dx|<=7
  { "mine", 832, 1 },      -- victim left of the mine tile 832..848, pushed right
}
local METH = {
  { "punchU", 14, false, { { 1, 300, "up" }, { 4, 4, "up+attack" } } },
  { "kickU", 28, false, { { 1, 300, "up" }, { 4, 4, "up+attack" } } },
  { "kickB", 28, true, { { 1, 1, "attack" } } },
  { "hop", 28, false, { { 1, 1, "down+T+jump+attack" } } },
  { "airkick", 50, false, { { 1, 1, "T+jump" }, { 1, 14, "T" }, { 15, 15, "attack" } } },
  { "runkickU", 40, false, { { 1, 8, "T+up" }, { 9, 9, "up+attack" }, { 10, 300, "up" } } },
  { "pushwalk", 13, false, "WALK" },
}
return function(L) lab = L
  local mapname = lab.env and lab.env.name or "?"
  for _, a in ipairs({ 0, 1 }) do
    local v = 1 - a
    for _, f in ipairs(FEAT) do
      local nm, E, s = f[1], f[2], f[3]
      for _, m in ipairs(METH) do
        for _, beh in ipairs(a == 0 and { "passive", "esc", "runaway" } or { "passive" }) do
          if beh ~= "runaway" or nm == "mine" then
            local str, fp, lp = "", nil, nil
            for d = 0, 40, 2 do
              local xv = E - s * d
              setup2(a, xv - s * m[2], s, v, xv, m[3] and s or -s)
              local ia = m[4]
              if ia == "WALK" then
                local stop, flee = false, false
                ia = function(t) if flee then return "A" end
                  if stop then return nil end
                  local q = lab.p(v)
                  if q.dead or not q.grounded or (q.x - E) * s >= 0 then stop = true; return nil end
                  for _, th in ipairs(lab.things()) do if th.type == 4 then flee = true; return "A" end end
                  return "T" end
              end
              local iv = nil
              if beh == "esc" then iv = function(t) if HP(v) < 100 then return (t % 2 == 0) and "T+jump" or "T" end end
              elseif beh == "runaway" then iv = function(t) if HP(v) < 100 or lab.p(v).x * s > xv * s + 4 then return "A" end end end
              local r = trial(a, v, ia, iv, 160, { vdirf = -s })
              local c = tcode(r)
              str = str .. c
              if c == "P" or c == "D" or c == "M" or c == "B" then fp = fp or d; lp = d end
            end
            N("HZ p%d %-8s %-8s %-7s d=0..40/2: %s | kill d=%s..%s", a, nm, m[1], beh, str, tostring(fp), tostring(lp))
          end
        end
      end
    end
  end
end
