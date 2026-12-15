-- what resets the wall-jump counter; attack-reset climbing. Map: blankarmed. Wall cols 20-21 h18, face x 848.
return function(lab)
  local C = lab.include("common")
  local FL = C.FLOOR - 0.15
  local function W() C.wall(20, 21, 18) end

  -- climb 3 wall jumps at apexes, then return the tick of the 3rd wall jump
  local function three(armed)
    C.setup(lab, 846, { draw = W, sword = armed })
    local r = C.climb(lab, { ks = { 18, 18, 14 }, hold = "toward", dir = "right", n = 52 })
    return r
  end
  lab.section("A action after 3 wall jumps (+d ticks), then mash jump holding toward")
  local acts = {
    { "nothing", function(t) return "" end },
    { "attack tap", function(t) return t == 1 and "attack" or "" end },
    { "attack hold 25", function(t) return t <= 25 and "attack" or "" end },
    { "attack+down tap", function(t) return t == 1 and "attack+down" or "" end },
    { "attack+up tap", function(t) return t == 1 and "attack+up" or "" end },
  }
  for _, armed in ipairs({ false, true }) do
    for _, d in ipairs({ 1, 10, 25 }) do
      for _, a in ipairs(acts) do
        local r = three(armed)
        local s0 = C.S(lab, 0)
        lab.run(d - 1, "right", nil, { log = false })
        local s1 = C.S(lab, 0)
        local states, wjs = {}, {}
        local lastst, tback
        local rec = C.trace(lab, 120, function(t, lab)
          local b = a[2](t)
          local p = C.S(lab, 0)
          if t > 1 and p.st == "jump" and not tback and lastst and lastst ~= "jump" then tback = t - 1 end
          lastst = p.st
          if t > 1 and (t % 2 == 0) then b = (b ~= "" and b .. "+" or "") .. "jump" end
          return (b ~= "" and b .. "+" or "") .. "right"
        end)
        local seq, prev = {}, nil
        for t = 1, #rec do
          local k = rec[t].st .. ":" .. rec[t].wj
          if k ~= prev then seq[#seq + 1] = ("t%d %s y%.0f"):format(t, k, FL - rec[t].y); prev = k end
          if #seq > 9 then break end
        end
        local nwj = C.first(rec, function(rr, t) return t > 1 and rr.wj > 0 and rec[t - 1].wj < rr.wj and rr.vy < -1 end)
        lab.note(("after3 armed=%s d=%d %-15s: at start y%.1f wj%d %s | first new wall jump t%s (vy %.2f, y %.1f) | %s"):format(
          tostring(armed), d, a[1], FL - s1.y, s1.wj, s1.st, tostring(nwj), nwj and rec[nwj].vy or 0, nwj and FL - rec[nwj].y or 0,
          table.concat(seq, ", ")))
      end
    end
  end

  lab.section("B attack-reset climbing loops (reactive), 900 ticks")
  -- reactive policy: hold toward; in jump state: if wj<3 and near the wall and vy >= th: press jump;
  -- if wj>=3 and vy >= tha: press attack (tap or hold ha ticks). Records height over time.
  local function loop(armed, th, tha, ha, toward_in_attack, mode)
    C.setup(lab, 846, { draw = W, sword = armed })
    local lastpress, atk_until = -5, -1
    local maxh, hist = 0, {}
    local rec = C.trace(lab, 900, function(t, lab)
      local p = C.S(lab, 0)
      local b = {}
      if t <= atk_until then b[#b + 1] = "attack" end
      if t == 1 then b[#b + 1] = "jump" end
      local near = lab.solid(p.x + 6, p.y) or lab.solid(p.x - 6, p.y)
      if p.st == "jump" and t > 1 and t - lastpress > 1 then
        if p.wj < 3 and near and p.vy >= th then b[#b + 1] = "jump"; lastpress = t
        elseif p.wj >= 3 and p.vy >= tha and t > atk_until + 1 then
          b[#b + 1] = "attack"; atk_until = t + ha - 1; lastpress = t
          if mode == "downatk" then b[#b + 1] = "down" end
        end
      end
      if p.st ~= "jump" and not toward_in_attack then return table.concat(b, "+") end
      b[#b + 1] = "right"
      return table.concat(b, "+")
    end)
    local m = 1e9
    for t = 1, #rec do m = math.min(m, rec[t].y); if t % 150 == 0 then hist[#hist + 1] = ("%d:%.0f/%.0f"):format(t, FL - rec[t].y, FL - m) end end
    local resets = 0
    for t = 2, #rec do if rec[t].wj == 1 and rec[t - 1].wj ~= 1 and rec[t].vy < -2.5 and not rec[t-1].grounded then resets = resets + 1 end end
    return FL - m, table.concat(hist, " "), rec, resets
  end
  for _, armed in ipairs({ false, true }) do
    for _, ha in ipairs({ 1, 25 }) do
      for _, th in ipairs({ -2.0, -0.5, 0.0 }) do
        for _, tha in ipairs({ -2.0, -0.5, 0.0, 1.0 }) do
          local h, hist, rec, resets = loop(armed, th, tha, ha, true)
          lab.note(("loop armed=%s atk_hold=%d jump@vy>=%.1f attack@vy>=%.1f: max %.1f px, first-wj-from-air %d | t:height/max %s | sword end %s"):format(
            tostring(armed), ha, th, tha, h, resets, hist, tostring(rec[#rec].sword)))
        end
      end
    end
  end

  lab.section("C attack durations in the air (from a standing jump at its apex, open air)")
  for _, armed in ipairs({ false, true }) do
    for _, a in ipairs({ { "tap", 1 }, { "hold 3", 3 }, { "hold 6", 6 }, { "hold 10", 10 }, { "hold 14", 14 }, { "hold 16", 16 }, { "hold 30", 30 } }) do
      for _, when in ipairs({ 3, 17 }) do
        C.setup(lab, 760, { sword = armed })
        local rec = C.trace(lab, 120, { {1, 1, "jump"}, {when, when + a[2] - 1, "attack"} })
        local seq, prev = {}, nil
        for t = 1, #rec do
          local k = rec[t].st
          if k ~= prev then seq[#seq + 1] = ("t%d %s y%.0f vx%.2f vy%.2f"):format(t, k, FL - rec[t].y, rec[t].vx, rec[t].vy); prev = k end
        end
        lab.note(("airatk armed=%s %s at t%d: %s | sword at end %s things %d"):format(tostring(armed), a[1], when,
          table.concat(seq, ", "), tostring(rec[120].sword), #lab.things()))
      end
    end
  end
end
