-- wall cling / slide. Map: blankarmed. Wall cols 20-21, 18 high: left face x=848, right face x=880.
return function(lab)
  local C = lab.include("common")
  local FL = C.FLOOR - 0.15
  local function W() C.wall(20, 21, 18) end
  local FACE = { R = 848, L = 880 }
  local TOW = { R = "right", L = "left" }
  local AWAY = { R = "left", L = "right" }
  local CB = { R = 4, L = 8 }

  lab.section("A cling start: standing jump at distance D, hold toward until contact, then hold H")
  local holds = { "toward", "none", "away", "up", "down", "toward+down", "toward+up" }
  local function hb(side, h)
    return (h:gsub("toward", TOW[side]):gsub("away", AWAY[side]):gsub("none", ""))
  end
  for _, side in ipairs({ "R", "L" }) do
    for _, armed in ipairs({ false, true }) do
      local Ds = { 2, 6, 10, 14, 18, 22, 26, 30, 34 }
      lab.table(("cling start side %s armed %s: cell = contact tick, vy@contact / cling tick (y above floor) / y after 90"):format(side, tostring(armed)),
        Ds, holds, function(D, h)
        local x = side == "R" and FACE.R - D or FACE.L + D
        C.setup(lab, x, { draw = W, facing = side == "R" and 1 or -1, sword = armed })
        local contact
        local rec = C.trace(lab, 90, function(t, lab)
          local p = lab.p(0)
          if not contact and t > 1 and bit.band(p.col, 12) ~= 0 then contact = t - 1 end
          local b = (t == 1) and "jump+" or ""
          if not contact then return b .. TOW[side] end
          return b .. hb(side, h)
        end)
        if not contact then return "nocontact" end
        local ct = C.first(rec, function(r) return r.cling ~= 0 end)
        return ("c%d %.2f/%s/%.1f"):format(contact, rec[contact].vy,
          ct and ("%d(%.1f)"):format(ct, FL - rec[ct].y) or "-", FL - rec[90].y)
      end, { corner = "D" })
    end
  end

  lab.section("B run-up arrival: run from 120 px away, jump when D px from the face, hold toward")
  for _, armed in ipairs({ false, true }) do
    lab.table("run-up arrival armed " .. tostring(armed) .. ": contact tick, vx,vy@contact / cling y / y after 120",
      { 4, 12, 20, 28, 36, 44, 52, 60, 70, 80 }, { "toward", "none-after-contact" }, function(D, h)
      C.setup(lab, FACE.R - 120, { draw = W, facing = 1, sword = armed })
      local jumped, contact = false, nil
      local rec = C.trace(lab, 120, function(t, lab)
        local p = lab.p(0)
        if not contact and jumped and bit.band(p.col, 12) ~= 0 then contact = t - 1 end
        local b = ""
        if not jumped and p.x >= FACE.R - D then jumped = true; b = "jump+" end
        if contact and h ~= "toward" then return b end
        return b .. "right"
      end)
      if not contact then return "nocontact" end
      local ct = C.first(rec, function(r) return r.cling ~= 0 end)
      return ("c%d %.2f,%.2f/%s/%.1f"):format(contact, rec[contact - 1] and rec[contact - 1].vx or 0, rec[contact].vy,
        ct and ("%.1f"):format(FL - rec[ct].y) or "-", FL - rec[120].y)
    end, { corner = "D" })
  end

  -- helper: get into a wj0 hang at about 31 px (jump from 2 px, hold toward)
  local function hang(side, armed, n)
    C.setup(lab, side == "R" and FACE.R - 2 or FACE.L + 2, { draw = W, facing = side == "R" and 1 or -1, sword = armed })
    lab.run(n or 40, { {1, 1, "jump"}, {1, n or 40, TOW[side]} }, nil, { log = false })
  end
  lab.section("C hang duration and inputs while hanging (wj0)")
  for _, side in ipairs({ "R", "L" }) do
    hang(side, false)
    local p = C.S(lab, 0)
    lab.note(("hang %s start: %s"):format(side, C.fmt(p)))
    local tests = { { "toward 600", TOW[side], 600 }, { "nothing 600", "", 600 }, { "away 300", AWAY[side], 300 }, { "up 300", "up", 300 },
      { "down", "down", 300 }, { "down+toward", "down+" .. TOW[side], 300 }, { "left+right", "left+right", 300 }, { "up+down", "up+down", 300 } }
    for _, tc in ipairs(tests) do
      hang(side, false)
      local y0 = lab.p(0).y
      local rec = C.trace(lab, tc[3], tc[2])
      local tl = C.first(rec, function(r) return r.cling == 0 end)
      local tg = C.first(rec, function(r) return r.grounded end)
      -- slide speed: average dy over ticks 30..40 if still airborne
      local v = (rec[40] and rec[30]) and (rec[40].y - rec[30].y) / 10 or 0
      lab.note(("hang %s %-12s: y0 %.1f -> end %.1f, cling lost t%s, grounded t%s, dy/t(30..40) %.3f, end %s"):format(side, tc[1],
        FL - y0, FL - rec[tc[3]].y, tostring(tl), tostring(tg), v, C.fmt(rec[tc[3]])))
    end
  end

  lab.section("D slide speed by wall-jump count (cling after n wall jumps), hold toward / toward+down")
  for _, n in ipairs({ 0, 1, 2, 3 }) do
    for _, dn in ipairs({ false, true }) do
      -- climb with presses at apexes, then cling
      local ks = ({ {}, {18}, {18,18}, {18,18,14} })[n + 1]
      C.setup(lab, FACE.R - 2, { draw = W })
      local r = C.climb(lab, { ks = ks, hold = function(t, wjc, p)
        if dn and wjc >= n and p.cling ~= 0 then return "right+down" end
        return "right" end, dir = "right", n = 150 })
      -- find slide terminal speed: dy over ticks after cling started with wj == n (or 4)
      local ct = C.first(r.rec, function(rr, t) return t > (r.wjt[#r.wjt] or 1) + 2 and rr.cling ~= 0 end)
      local s = "-"
      if ct then
        local a, b = ct + 15, ct + 25
        if r.rec[b] and not r.rec[b].grounded then s = ("%.3f"):format((r.rec[b].y - r.rec[a].y) / 10)
        else
          -- reached floor: average over the cling part
          local tg = C.first(r.rec, function(rr, t) return t > ct and rr.grounded end) or #r.rec
          s = ("~%.3f (floor at t%d)"):format((r.rec[tg].y - r.rec[ct].y) / math.max(1, tg - ct), tg)
        end
      end
      lab.note(("slide after %d wj, down=%s: cling at t%s y%.1f, wj field %d, slide px/t %s, sprite %d, 0x99 %d"):format(n, tostring(dn), tostring(ct),
        ct and FL - r.rec[ct].y or 0, ct and r.rec[ct].wj or -1, s, ct and r.rec[ct].sprite or -1, ct and r.rec[ct + 1].c99 or 0))
    end
  end

  lab.section("E leaving a hang (wj0, ~31 px): each exit")
  for _, side in ipairs({ "R", "L" }) do
    for _, armed in ipairs({ false, true }) do
      local exits = {
        { "jump", { {1,1,"jump"} } },
        { "jump+toward", { {1,1,"jump"}, {1,80,TOW[side]} } },
        { "down+jump", { {1,1,"jump+down"} } },
        { "attack tap", { {1,1,"attack"} } },
        { "attack hold20", { {1,20,"attack"} } },
        { "attack+toward", { {1,1,"attack"}, {1,80,TOW[side]} } },
        { "attack+away", { {1,1,"attack"}, {1,80,AWAY[side]} } },
        { "attack+down", { {1,1,"attack+down"} } },
        { "jump then attack+2", { {1,1,"jump"}, {3,3,"attack"} } },
        { "away 30", { {1,30,AWAY[side]} } },
        { "down 1", { {1,1,"down"} } },
      }
      for _, ex in ipairs(exits) do
        hang(side, armed)
        local rec = C.trace(lab, 80, ex[2])
        local tl = C.first(rec, function(r) return r.cling == 0 end)
        local tg = C.first(rec, function(r) return r.grounded end)
        local m = 1e9; for t = 1, 80 do m = math.min(m, rec[t].y) end
        lab.note(("exit %s armed=%s %-18s: t1 %s vx%.2f vy%.2f | cling off t%s, land t%s at x%.1f (dx %.1f), apex %.1f, wj %d, sword %s, things %d"):format(
          side, tostring(armed), ex[1], rec[1].st, rec[1].vx, rec[1].vy, tostring(tl), tostring(tg), tg and rec[tg].x or 0,
          tg and math.abs(rec[tg].x - rec[1].x) or 0, FL - m, rec[3].wj, tostring(rec[80].sword), #lab.things()))
      end
    end
  end
end
