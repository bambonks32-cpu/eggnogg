-- session 2: boomerang detail with re-throw from the same jump, loops, and the relay (MAP=maps/box9)
return function(lab)
  local C = lab.include("common")
  local F = C.F
  C.reset(lab)
  local S0 = lab.save()
  local WALL = 1040
  local AIMS = { N = 0, U1 = 1, D1 = -1, D2 = -2, D3 = -3 }
  local function spec(kind, aim)
    local s, press
    if kind == "stand" then s = { { 1, 1, "right" } }; press = 2; s[#s + 1] = { press, press + 14, "right" }
    else local jt = tonumber(kind:sub(5)); s = { { 1, 1, "jump" } }; press = 1 + jt end
    s[#s + 1] = { press, press + 16, "attack" }
    local n = AIMS[aim]
    if n > 0 then s[#s + 1] = { press + 15 - n, press + 14, "up" } elseif n < 0 then s[#s + 1] = { press + 15 + n, press + 14, "down" } end
    return s, press
  end
  -- one trial: throw, jump at press+k (hold), on catch press attack next tick; follow up to nloops catches
  local function trial(d, kind, aim, k, hold, loops)
    lab.load(S0)
    lab.place(0, { x = WALL - d, sword = true, facing = 1 }); lab.place(1, { x = 560, sword = true, facing = 1 })
    C.q(lab, 12)
    local s, press = spec(kind, aim)
    local rels, catches, dead = {}, {}, nil
    local catchinfo
    local jumpk = { press + k }
    lab.run(400, function(t)
      local b = {}
      for _, seg in ipairs(s) do if t >= seg[1] and t <= seg[2] then b[#b + 1] = seg[3] end end
      for _, j in ipairs(jumpk) do if t == j then b[#b + 1] = "jump" end end
      if hold == "toward" and #rels > 0 and t > rels[#rels] then b[#b + 1] = "right" end
      local c = catches[#catches]
      if c and t >= c + 1 and t <= c + 17 then b[#b + 1] = "attack" end
      return table.concat(b, "+")
    end, nil, { log = false, each = function(t, lab)
      local p = lab.p(0)
      local had = (#rels == #catches)
      if not p.sword and #rels == #catches then rels[#rels + 1] = t
        -- schedule the next jump of a loop at the same delay from this release
        if loops and #rels >= 2 then jumpk[#jumpk + 1] = t + (k - 15) end
      end
      if p.sword and #catches < #rels then catches[#catches + 1] = t; if not catchinfo then catchinfo = F("h%.0f %s", 143.85 - p.y, p.grounded and "G" or "A") end end
      if p.dead and not dead then dead = t end
    end, stop = function(t, lab) return dead or (#rels >= (loops or 2)) end })
    return rels, catches, dead, catchinfo, press
  end
  lab.section("boomerang with re-throw")
  local rows = {
    { "stand", "N", lab.range(40, 96, 2) },
    { "stand", "D1", lab.range(24, 48, 2) }, { "stand", "D2", lab.range(24, 48, 2) },
    { "jump10", "N", lab.range(24, 48, 2) }, { "jump2", "D2", lab.range(24, 48, 2) }, { "stand", "U1", lab.range(56, 72, 4) },
  }
  for _, r in ipairs(rows) do
    for _, d in ipairs(r[3]) do
      local cells = {}
      local bestgap
      for _, hold in ipairs({ "none", "toward" }) do
        local ks = {}
        for k = 16, 110 do
          local rels, cs, dead, ci, press = trial(d, r[1], r[2], k, hold)
          if cs[1] and not dead then
            local ok = rels[2] ~= nil
            ks[#ks + 1] = k .. (ok and "R" or "c")
            if ok and (not bestgap or rels[2] - rels[1] < bestgap.g) then bestgap = { g = rels[2] - rels[1], k = k, hold = hold, ci = ci } end
          end
        end
        cells[#cells + 1] = hold .. ":" .. (#ks > 0 and table.concat(ks, " ") or "none")
      end
      lab.note(F("%s %s d%d: %s%s", r[1], r[2], d, table.concat(cells, " | "), bestgap and F(" || best re-throw: k%d %s, gap between releases %d (catch %s)", bestgap.k, bestgap.hold, bestgap.g, bestgap.ci) or ""))
    end
  end
  lab.note("k = jump press tick after the attack press; R = caught and the re-throw (attack the tick after the catch) left from the same jump; c = caught but no re-throw (landed first)")

  -- endless loops: repeat the same delay after each release
  lab.section("loops")
  for _, cfg in ipairs({ { "stand", "D1", 32, 34 }, { "stand", "D2", 32, 36 }, { "jump10", "N", 32, 24 }, { "stand", "N", 48, 42 } }) do
    local best
    for k = cfg[4] - 6, cfg[4] + 10 do
      local rels, cs, dead = trial(cfg[3], cfg[1], cfg[2], k, "none", 8)
      if not best or #rels > #best.r then best = { r = rels, k = k, dead = dead } end
    end
    local gaps = {}
    for i = 2, #best.r do gaps[#gaps + 1] = tostring(best.r[i] - best.r[i - 1]) end
    lab.note(F("%s %s d%d, next jump at (release + k-15) after every release, best k %d: %d releases, gaps %s, died %s", cfg[1], cfg[2], cfg[3], best.k, #best.r, table.concat(gaps, ","), tostring(best.dead)))
  end
end
