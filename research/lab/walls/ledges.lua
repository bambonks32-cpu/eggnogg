-- ledges, coyote, holes, stairs, overhang. Map: blankarmed.
return function(lab)
  local C = lab.include("common")
  local FL = C.FLOOR - 0.15
  -- platform cols 4..18 rows 18..21: top y 288, right edge x 832, drop 64 px
  local function P() C.box(4, 18, 18, 21) end
  local EDGE, TOP = 832, 288 - 0.15

  lab.section("A coyote: leave the ledge, press jump at offset o from the leave tick")
  local function leave_tick(rec)
    return C.first(rec, function(r) return r.st == "jump" end)
  end
  local starts = {
    { "run from 4px", 4, "right" }, { "run from 12px", 12, "right" }, { "run from 40px", 40, "right" }, { "run from 100px", 100, "right" },
    { "glide (release 6px before)", 30, "glide" }, { "slide from 100px", 100, "slide" }, { "slide keep down", 100, "slidekeep" },
  }
  local function inputs(kind, x0, o, L, armed)
    return function(t, lab)
      local p = lab.p(0)
      local b = {}
      if kind == "glide" then
        if p.x < EDGE - 6 and t < 40 then b[#b + 1] = "right" end
      elseif kind == "slide" or kind == "slidekeep" then
        b[#b + 1] = "right"
        if t == 12 then b[#b + 1] = "down+jump" end
        if t > 12 and (kind == "slidekeep" or (L and t < L + o) or (not L)) then b[#b + 1] = "down" end
      else
        b[#b + 1] = "right"
      end
      if L and t == L + o then b[#b + 1] = "jump" end
      return table.concat(b, "+")
    end
  end
  local offs = lab.range(-3, 9)
  for _, armed in ipairs({ false, true }) do
    local names = {}
    for _, s in ipairs(starts) do names[#names + 1] = s[1] end
    -- dry runs
    local Ls, vxs = {}, {}
    for _, s in ipairs(starts) do
      C.setup(lab, EDGE - s[2], { draw = P, sword = armed, from_y = 200 })
      local rec = C.trace(lab, 90, inputs(s[3], EDGE - s[2], 0, nil, armed))
      Ls[s[1]] = leave_tick(rec)
      vxs[s[1]] = Ls[s[1]] and rec[Ls[s[1]]].vx or 0
    end
    for _, s in ipairs(starts) do lab.note(("armed=%s %s: leave tick %s vx %.2f"):format(tostring(armed), s[1], tostring(Ls[s[1]]), vxs[s[1]])) end
    lab.table(("coyote armed=%s: cell = tick of the jump relative to leave tick (vx after) or no"):format(tostring(armed)), offs, names, function(o, name)
      local s
      for _, ss in ipairs(starts) do if ss[1] == name then s = ss end end
      local L = Ls[name]
      if not L then return "noleave" end
      C.setup(lab, EDGE - s[2], { draw = P, sword = armed, from_y = 200 })
      local rec = C.trace(lab, L + 30, inputs(s[3], EDGE - s[2], o, L, armed))
      local tj = C.first(rec, function(r, t) return t >= L - 4 and r.vy < -2.3 end)
      local L2 = leave_tick(rec)
      if not tj then return ("no(L%+d)"):format((L2 or 0) - L) end
      return ("%+d %.2f%s"):format(tj - L, rec[tj].vx, rec[tj].grounded and "g" or "")
    end, { corner = "o" })
  end

  lab.section("B standing at the edge: feet x vs falling")
  for _, e in ipairs({ -3, -1, -0.5, -0.01, 0, 0.5, 3, 5.9, 6, 8 }) do
    C.setup(lab, EDGE + e, { draw = P, from_y = 200, settle = 1 })
    lab.place(0, { x = EDGE + e, y = TOP })
    local rec = C.trace(lab, 20, nil)
    lab.note(("edge offset %+.2f: after 20 ticks %s"):format(e, C.fmt(rec[20])))
  end

  lab.section("C one-tile holes in the floor (run across)")
  for _, wdt in ipairs({ 1, 2, 3 }) do
    for _, how in ipairs({ "run", "slide", "walk-armed", "jump-before" }) do
      for _, armed in ipairs({ false, true }) do
        local draw = function() C.box(24, 23 + wdt, 22, 22, C.EMPTY) end
        C.setup(lab, C.cx(24) - 100, { draw = draw, sword = armed })
        local rec = C.trace(lab, 120, function(t, lab)
          local b = "right"
          if how == "slide" and t == 40 then b = b .. "+down+jump" elseif how == "slide" and t > 40 then b = b .. "+down" end
          if how == "jump-before" and lab.p(0).x >= C.cx(24) - 20 and lab.p(0).grounded and t < 60 then b = b .. "+jump" end
          return b
        end)
        local fell = C.first(rec, function(r) return r.y > FL + 1 end)
        lab.note(("hole w%d %-11s armed=%s: fell in %s, end %s"):format(wdt, how, tostring(armed), fell and ("t" .. fell) or "no", C.fmt(rec[120])))
      end
    end
  end

  lab.section("D stairs: 4 one-tile steps (cols 22..25), from 40 px before")
  local function S() for k = 1, 4 do C.box(21 + k, 21 + k, 22 - k, 21) end; C.box(26, 32, 18, 21) end
  for _, armed in ipairs({ false, true }) do
    for _, how in ipairs({ "hold right", "mash", "mash+right", "jump on landing (buffer 3 before)", "press every 8" }) do
      C.setup(lab, C.cx(22) - 40, { draw = S, sword = armed })
      local rec = C.trace(lab, 300, function(t, lab)
        local p = lab.p(0)
        local b = { "right" }
        if how == "mash" then b = {} end
        if (how == "mash" or how == "mash+right") and t % 2 == 1 then b[#b + 1] = "jump" end
        if how == "press every 8" and t % 8 == 1 then b[#b + 1] = "jump" end
        if how:sub(1, 4) == "jump" and t % 4 == 1 then b[#b + 1] = "jump" end
        return table.concat(b, "+")
      end)
      local top = C.first(rec, function(r) return r.grounded and r.y < FL - 63 end)
      lab.note(("stairs armed=%s %-34s: reached top (64 px) at t%s; end %s"):format(tostring(armed), how, tostring(top), C.fmt(rec[300])))
    end
  end
end
