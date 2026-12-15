return function(lab)
  local C = lab.include("common")
  local m = "flat"
  if lab.solid(600, 120) then m = "ledge" end
  if lab.solid(890, 100) and lab.solid(890, 136) then m = "wall4" end
  if lab.solid(890, 120) and not lab.solid(890, 136) then m = "tun1" end
  lab.note("map=" .. m)
  local function slide_at(X, extra)
    return function(t, lab, ctx)
      local p = lab.p(0)
      if not ctx.s and p.x >= X then ctx.s = t; return "right+down+jump" end
      if ctx.s then return extra and extra(t - ctx.s, p) or "right+down" end
      return "right"
    end
  end
  local function go(armed, f, n, x0)
    C.setup(lab, x0 or 545, 1, armed, 536)
    local ctx = {}
    local tr = C.trace(lab, n, function(t, lab) return f(t, lab, ctx) end)
    return tr, ctx
  end
  if m == "ledge" then
    lab.section("slide off ledge (edge x=784, drop 32 px)")
    for _, armed in ipairs({ false, true }) do
      for _, d in ipairs({ 2, 10, 20, 40, 60 }) do
        for _, mode in ipairs({ "right+down", "down", "right", "none" }) do
          local tr = go(armed, slide_at(784 - d, function(dt) return dt < 2 and "right+down" or (mode ~= "none" and mode or nil) end), 200)
          local lv, ld = -1, -1
          for t = 1, #tr do if lv < 0 and tr[t].x > 784 and not tr[t].g then lv = t end if lv > 0 and ld < 0 and t > lv and tr[t].g then ld = t end end
          lab.note(("slideoff armed=%s d=%d hold=%s leave_t=%d vx_leave=%.2f land_t=%d x_land=%.1f vx_land=%.2f states=%s air_vx=%s"):format(
            tostring(armed), d, mode, lv, lv > 0 and tr[lv].vx or 0, ld, ld > 0 and tr[ld].x or 0, ld > 0 and tr[ld].vx or 0, C.states(tr),
            lv > 0 and C.strace(tr, lv, math.min(lv + 12, #tr)) or ""))
        end
      end
      -- coyote jump from a slide: slide at 784-20, then press jump c ticks after leaving
      local s = {}
      for c = 0, 8 do
        local tr = go(armed, function(t, lab, ctx)
          local p = lab.p(0)
          if not ctx.s and p.x >= 764 then ctx.s = t; return "right+down+jump" end
          if ctx.s and not ctx.lv and not p.grounded then ctx.lv = t end
          if ctx.lv and t == ctx.lv + c then return "right+jump" end
          if ctx.lv then return "right" end
          if ctx.s then return "right+down" end
          return "right"
        end, 200)
        local miny = 999 for t = 1, #tr do miny = math.min(miny, tr[t].y) end
        local ld = -1 for t = 2, #tr do if tr[t].g and tr[t].x > 790 then ld = t break end end
        s[#s + 1] = ("c%d:miny=%.1f xland=%.0f"):format(c, miny, ld > 0 and tr[ld].x or -1)
      end
      lab.note(("slide coyote armed=%s %s"):format(tostring(armed), table.concat(s, " ")))
    end
  elseif m == "wall4" then
    lab.section("slide into a wall (face x=880)")
    for _, armed in ipairs({ false, true }) do
      for _, d in ipairs({ 5, 20, 40, 60, 80 }) do
        local tr = go(armed, slide_at(880 - d, function(dt) return "right+down" end), 240)
        local hit = -1 for t = 1, #tr do if bit.band(tr[t].col, 4) ~= 0 then hit = t break end end
        lab.note(("slidewall armed=%s d=%d hit_t=%d vx_before=%.2f vx_hit=%.2f then: %s states=%s"):format(tostring(armed), d, hit,
          hit > 1 and tr[hit - 1].vx or 0, hit > 0 and tr[hit].vx or 0, hit > 0 and C.strace(tr, hit, hit + 10) or "", C.states(tr)))
      end
      local tr = go(armed, function() return "right" end, 200)
      local hit = -1 for t = 1, #tr do if bit.band(tr[t].col, 4) ~= 0 then hit = t break end end
      lab.note(("runwall armed=%s hit_t=%d vx_before=%.2f vx: %s states=%s"):format(tostring(armed), hit, tr[hit - 1].vx, C.strace(tr, hit, hit + 12), C.states(tr)))
    end
  elseif m == "tun1" then
    lab.section("slide / jump in a one-tile tunnel (x 880..976)")
    for _, armed in ipairs({ false, true }) do
      local tr = go(armed, slide_at(870, function(dt, p) return "right+down" end), 220)
      local s = {}
      for t = 1, #tr do if tr[t].x >= 880 and tr[t].x < 976 then s[#s + 1] = 1 end end
      lab.note(("tunnel slide armed=%s ticks_in_tunnel=%d states=%s exit_vx=%.2f"):format(tostring(armed), #s, C.states(tr), tr[#tr].vx))
      for _, jx in ipairs({ 884, 900, 940 }) do
        local tr2 = go(armed, function(t, lab, ctx)
          local p = lab.p(0)
          if not ctx.j and p.x >= jx then ctx.j = t; return "right+jump" end
          return "right"
        end, 220)
        local b = -1 for t = 1, #tr2 do if bit.band(tr2[t].col, 2) ~= 0 then b = t break end end
        lab.note(("tunnel jump@%d armed=%s ceiling_t=%d vx around: %s y: %s"):format(jx, tostring(armed), b, b > 0 and C.strace(tr2, b - 2, b + 6) or "", b > 0 and C.strace(tr2, b - 2, b + 6, "y") or ""))
      end
    end
  else
    lab.section("slide vs opponent (P1 idle at 840, P0 slides from D px away at full speed)")
    for _, armed in ipairs({ false, true }) do
      for _, p1 in ipairs({ "armed_mid", "armed_up", "armed_down", "unarmed", "armed_away" }) do
        local row = {}
        for _, D in ipairs({ 14, 20, 30, 40, 50, 60, 70, 80 }) do
          C.setup(lab, 545, 1, armed, 900, p1 ~= "unarmed")
          lab.place(1, { x = 840, facing = p1 == "armed_away" and 1 or -1, sword = p1 ~= "unarmed" })
          lab.run(10, nil, nil, { log = false })
          lab.place(0, { x = 545 })
          lab.run(5, nil, nil, { log = false })
          local in1 = (p1 == "armed_up") and "up" or ((p1 == "armed_down") and "down" or nil)
          local ctx = {}
          local res = "?"
          lab.run(200, function(t, lab)
            local p = lab.p(0)
            if not ctx.s and p.x >= 840 - D then ctx.s = t; return "right+down+jump" end
            if ctx.s then return "right+down" end
            return "right"
          end, in1, { log = false, stop = function(t, lab) return lab.p(0).dead or lab.p(1).dead end })
          local a, b = lab.p(0), lab.p(1)
          if a.dead and b.dead then res = "both" elseif a.dead then res = "P0dies" elseif b.dead then res = "P1dies"
          elseif a.x > b.x + 6 then res = string.format("past(%.0f)", a.x - b.x) else res = string.format("front(%.0f)", b.x - a.x) end
          row[#row + 1] = ("D%d:%s"):format(D, res)
        end
        lab.note(("slide_vs armed=%s P1=%s  %s"):format(tostring(armed), p1, table.concat(row, " ")))
      end
    end
  end
end
