-- MAP=maps/hzD. Measured times for room designs. Start: p0 at x 760 standing, unarmed, facing right (tick 1 = first input tick).
-- R1 platform 3 tiles up (cols 21-25 row 6: top y 96) reachable only by a mine jump; R2 5-tile wall at col 21;
-- R3 water cols 21-24; R4 pit cols 21-24 (no mine); R5 pit cols 21-25 with a map-lit mine.
return function(lab)
  local C = lab.include("common")
  local FL = 143.85
  local function frz() lab.poke(1, 0x0D, "i8", 120) end
  local rooms = {
    R1 = { build = function() C.box(21, 6, 25, 6, C.SOLID) end, goal = function(p) return p.grounded and p.y <= 96.5 end },
    R2 = { build = function() C.box(21, 4, 21, 8, C.SOLID) end, goal = function(p) return p.grounded and p.y <= 64.5 end },
    R3 = { build = function() C.box(21, 9, 24, 9, C.WATER) end, goal = function(p) return p.grounded and p.x > 928 end },
    R4 = { build = function() C.set(20, 9, C.SOLID) C.box(21, 9, 24, 11, C.EMPTY) end, goal = function(p) return p.grounded and p.x > 928 end },
    R5 = { build = function() C.box(21, 9, 25, 11, C.EMPTY) end, goal = function(p) return p.grounded and p.x > 944 end },
  }
  -- generic runner: inp(t, ctx) with ctx.lit (lighting tick) ; returns goal tick or nil
  local function attempt(room, x0, inp, n, maplight)
    lab.reset() C.park(lab, 1)
    C.set(22, 9, C.SOLID) C.set(24, 9, C.SOLID)
    rooms[room].build()
    lab.place(0, { x = x0, facing = 1, sword = false }) lab.run(20, nil, nil, { log = false, each = frz })
    local ctx = { presses = 0 }
    local done, dead
    lab.run(n or 300, function(t, L) return inp(t, ctx, L.p(0)) end, nil, { log = false, each = function(t)
      frz()
      if maplight and t == maplight then C.trigger(856, 150) end
      if not ctx.lit and C.thing(lab, 4) then ctx.lit = t end
      local p = lab.p(0)
      if not dead and p.dead then dead = t end
      if not done and not p.dead and rooms[room].goal(p) then done = t end
    end, stop = function() return done or dead end })
    return done, dead
  end
  -- mine-jump recipe: run right w ticks, then nothing; jump J ticks after lighting; dir policy after the blast (a ticks after lighting+44)
  local function minejump(room, w, J, a, hold, wj)
    return attempt(room, 760, function(t, ctx, p)
      local s = ""
      if t <= w then s = "right" end
      if ctx.lit then
        local r = t - ctx.lit
        if hold == "toward" then s = "right" end
        if r == J then s = s .. "+jump" ctx.jt = t ctx.presses = 1 end
        if hold ~= "toward" and r >= 44 + a then s = "right" .. (r == J and "+jump" or "") end
        if wj and ctx.presses >= 1 and ctx.presses <= 3 and r > J and not ctx.prev and not p.grounded and p.vy >= wj[ctx.presses] then
          s = s .. "+jump" ctx.presses = ctx.presses + 1 ctx.prev = true return s end
      end
      ctx.prev = false
      return s
    end, 400)
  end
  local function sweep(label, f, params)
    local best, bestp, n, okn = nil, nil, 0, 0
    for _, p in ipairs(params) do
      n = n + 1
      local d = f(unpack(p))
      if d then okn = okn + 1 if not best or d < best then best, bestp = d, p end end
    end
    lab.note(("%s: best %s (params %s); %d of %d combos succeed"):format(label, tostring(best), bestp and table.concat(bestp, ",") or "-", okn, n))
    return best
  end
  lab.section("R1 table")
  lab.table("R1 goal tick (any a in 0,2,4,6: min); rows w = run ticks, cols J = jump ticks after lighting", lab.range(30, 46, 1), lab.range(29, 38, 1), function(w, J)
    local b for a = 0, 6, 2 do local d = minejump("R1", w, J, a) if d and (not b or d < b) then b = d end end return b and tostring(b) or "." end, { corner = "w\\J" })
  lab.section("R3 table")
  lab.table("R3 goal tick; rows w, cols J (hold right from the jump)", lab.range(30, 46, 1), lab.range(29, 38, 1), function(w, J)
    local d = attempt("R3", 760, function(t, ctx) local s = t <= w and "right" or ""
      if ctx.lit and t - ctx.lit >= J then s = "right" .. ((t - ctx.lit == J) and "+jump" or "") end return s end, 300)
    return d and tostring(d) or "." end, { corner = "w\\J" })
  lab.section("R2 per J")
  local TH = { -2, -1.5, -1, -0.5, 0 }
  for _, J in ipairs({ 31, 32, 33, 34, 35, 36, 37 }) do
    local ok, best, worst = 0, nil, nil
    for _, a in ipairs(TH) do for _, b in ipairs(TH) do for _, c in ipairs(TH) do
      local d = minejump("R2", 60, J, 0, "toward", { a, b, c })
      if d then ok = ok + 1 best = math.min(best or 999, d) worst = math.max(worst or 0, d) end
    end end end
    lab.note(("R2 J%d: %d/125 succeed, times %s..%s"):format(J, ok, tostring(best), tostring(worst)))
  end
  lab.section("R5 pit 5, start 540, map lights mine at tick L")
  for L = 96, 112 do
    local s = {}
    for j = 128, 156 do
      local d = attempt("R5", 540, function(t) if t == j then return "right+jump" end return "right" end, 300, L)
      if d then s[#s + 1] = ("j%d:%d"):format(j, d) end
    end
    lab.note(("R5 L%d: %s"):format(L, #s > 0 and table.concat(s, " ") or "-"))
  end
end
