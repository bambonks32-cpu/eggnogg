-- Step 5: speed chains. ENV=flat. Odometer with x wrap (flat floor is translation invariant).
-- For each policy: standing start ticks to 200/400/600 px, and flying start (after 120 ticks of running) ticks for 600 px.
return function(lab)
  local C = lab.include("common"); C.init(lab)
  local A, J, R, L, D, U = 1, 2, 4, 8, 16, 32
  local F = R
  local WRAP_HI, WRAP_D = 980, 352
  local function st() return C.let(0) end
  local function tm() return lab.peek(0, 0x8C, "u32") end
  local function sub() return lab.peek(0, 0x88, "u8") end
  local function vx() return lab.peek(0, 0x34, "f32") end
  local function setup(armed)
    lab.reset()
    lab.place(0, { x = 620, facing = 1, sword = armed })
    lab.place(1, { x = 545, facing = -1, sword = false })
    lab.run(20, nil, nil, { log = false })
  end
  -- run one policy; pol(ctx) -> mask. ctx: t (tick of this phase), l, tm, sub, vx, y, mem (table)
  local function measure(armed, mk, flying, maxt)
    setup(armed)
    local odo, x0 = 0, lab.peek(0, 0x24, "f32")
    local function wrap()
      local x = lab.peek(0, 0x24, "f32")
      if x > WRAP_HI then lab.poke(0, 0x24, "f32", x - WRAP_D); odo = odo + WRAP_D
        local x1 = lab.peek(1, 0x24, "f32") -- keep p1 behind
      end
    end
    if flying then
      lab.run(120, function() return "right" end, nil, { log = false, each = function() wrap() end })
      odo = 0; x0 = lab.peek(0, 0x24, "f32")
    end
    local pol = mk()
    local mem = {}
    local marks = {}
    local dead = false
    local n = 0
    local maxv = 0
    lab.run(maxt or 900, function(t)
        local ctx = { t = t, l = st(), tm = tm(), sub = sub(), vx = vx(), y = lab.peek(0, 0x28, "f32"), mem = mem,
          sw = lab.peek(0, 0x11, "u8") == 0 }
        return pol(ctx)
      end, nil, { log = false, each = function(t)
        wrap()
        n = t
        local d = odo + lab.peek(0, 0x24, "f32") - x0
        if vx() > maxv then maxv = vx() end
        for _, m in ipairs({ 200, 400, 600 }) do if not marks[m] and d >= m then marks[m] = t end end
        if C.dead(0) then dead = true end
      end, stop = function() return marks[600] ~= nil or dead end })
    return marks, dead, maxv
  end
  local results = {}
  local function test(name, armed, mk)
    local m1, d1 = measure(armed, mk, false)
    local m2, d2, mv = measure(armed, mk, true)
    local r = { name = name, armed = armed, s200 = m1[200] or 9999, s400 = m1[400] or 9999, s600 = m1[600] or 9999,
      f600 = m2[600] or 9999, dead = d1 or d2, maxv = mv }
    results[#results + 1] = r
    lab.note(("S %-34s %s std200=%4d std400=%4d std600=%4d fly600=%4d avg=%.3f maxvx=%.2f%s"):format(name,
      armed and "A" or "U", r.s200, r.s400, r.s600, r.f600, 600 / r.f600, mv, r.dead and " DEAD" or ""))
  end
  ---------------------------------------------------------------- policies
  local function P_run() return function() return function() return F end end end
  -- fleche chain: tap attack while running once run timer >= P
  local function P_fleche(P, hold)
    return function() return function(c)
      if c.l == "r" and c.tm >= P then return F + A end
      if c.l == "t" and hold and c.tm < hold then return F + A end
      return F
    end end
  end
  -- glide stab chain: release + attack when run timer >= R; endmode "run" (hold F from stance) or "jump" (F+J at stance)
  local function P_glide(R, endmode, jt, lt)
    return function() return function(c)
      local m = c.mem
      if c.l == "r" then
        if c.tm >= R and c.tm > 0 then return A end
        return F
      elseif c.l == "b" then
        if endmode == "jump" and c.tm == (jt or 23) then return F + J end
        if endmode == "jump" and c.tm >= (jt or 23) then return F end
        return 0
      elseif c.l == "j" then
        -- landing stab: attack on the predicted landing tick
        if lt and c.tm == lt then return A end
        return F
      end
      return F
    end end
  end
  -- landing-stab loop: running jump, attack on landing tick (jump timer == lt), stab, F+J at stab tick jt, ...
  local function P_landstab(lt, jt, startR)
    return function() return function(c)
      if c.l == "r" then if c.tm >= startR then return F + J end return F end
      if c.l == "j" then if c.tm == lt then return A end return F end
      if c.l == "b" then if c.tm == jt then return F + J end if c.tm > jt then return F end return 0 end
      if c.l == "s" then return F + J end
      return F
    end end
  end
  -- slide loop: run R ticks, slide (F+D+J), keep sliding S ticks (hold D, plus F if hf), release -> run
  local function P_slide(R, S, hf)
    return function() return function(c)
      if c.l == "r" then if c.tm >= R then return F + D + J end return F end
      if c.l == "l" or c.l == "d" or c.l == "q" then
        if c.tm < S then return D + (hf and F or 0) end
        return F
      end
      return F
    end end
  end
  -- bunny hop: hold F, press J when on ground or buffered k ticks before landing
  local function P_hop(k)
    return function() return function(c)
      if c.l == "j" and c.tm >= 36 - k then return F + ((c.tm % 2 == 0) and J or 0) end
      if c.l == "r" or c.l == "s" then return F + ((c.t % 2 == 0) and J or 0) end
      return F
    end end
  end
  -- landing slide loop: running jump (after run R), in air hold F+D and press J at jump timer k, slide S, release
  local function P_landslide(R, k, S)
    return function() return function(c)
      if c.l == "r" then
        if c.mem.pend and c.tm < 8 then return F + D end
        c.mem.pend = nil
        if c.tm >= R then return F + J end return F end
      if c.l == "j" then if c.tm == k then c.mem.pend = true; return F + D + J end if c.tm > k then return F + D end return F end
      if c.l == "l" or c.l == "d" or c.l == "q" then c.mem.pend = nil; if c.tm < S then return D + F end return F end
      return F
    end end
  end
  -- air fleche: running jump after run R, attack at jump timer k
  local function P_airfleche(R, k)
    return function() return function(c)
      if c.l == "r" then if c.tm >= R then return F + J end return F end
      if c.l == "j" then if c.tm == k then return F + A end return F end
      return F
    end end
  end
  -- unarmed: running kick (hop kick) when run timer >= P; repress on landing (stance) if chain
  local function P_ukick(P)
    return function() return function(c)
      if c.l == "r" then if c.tm >= P then return F + A end return F end
      if c.l == "s" then return F + ((c.t % 2 == 0) and A or 0) end
      return F
    end end
  end
  -- unarmed kick-hop: running jump after R, attack at air tick k
  local function P_ukickhop(R, k)
    return function() return function(c)
      if c.l == "r" then if c.tm >= R then return F + J end return F end
      if c.l == "j" then if c.tm == k then return F + A end return F end
      return F
    end end
  end
  -- throw-away: hold attack H ticks once running R, then run unarmed
  local function P_throw(R, H)
    return function() return function(c)
      if not c.sw then return F end
      if c.l == "r" and c.tm >= R then return F + A end
      if c.l == "t" then return F + A end
      return F
    end end
  end
  ---------------------------------------------------------------- tests
  lab.section("speed")
  test("run", true, P_run())
  test("run", false, P_run())
  for P = 1, 40, 3 do test("fleche_P" .. P, true, P_fleche(P)) end
  for _, hold in ipairs({ 3, 6, 7 }) do test("fleche_P1_hold" .. hold, true, P_fleche(1, hold)) end
  for R = 1, 40, 3 do test("glide_run_R" .. R, true, P_glide(R, "run")) end
  for R = 1, 40, 6 do for jt = 13, 22, 3 do test(("glide_jump_R%d_j%d"):format(R, jt), true, P_glide(R, "jump", jt, 35)) end end
  for lt = 33, 36 do for jt = 13, 22, 3 do test(("landstab_l%d_j%d"):format(lt, jt), true, P_landstab(lt, jt, 1)) end end
  for _, arm in ipairs({ true, false }) do
    for R = 8, 40, 8 do for S = 1, 31, 10 do test(("slide_R%d_S%d"):format(R, S), arm, P_slide(R, S, true)) end end
    for k = 0, 10, 5 do test("hop_k" .. k, arm, P_hop(k)) end
    for R = 1, 30, 10 do for k = 29, 36 do for S = 1, 21, 10 do
      test(("landslide_R%d_k%d_S%d"):format(R, k, S), arm, P_landslide(R, k, S)) end end end
  end
  for R = 1, 31, 10 do for k = 1, 36, 5 do test(("airfleche_R%d_k%d"):format(R, k), true, P_airfleche(R, k)) end end
  for P = 1, 40, 3 do test("ukick_P" .. P, false, P_ukick(P)) end
  for R = 1, 31, 10 do for k = 28, 36 do test(("ukickhop_R%d_k%d"):format(R, k), false, P_ukickhop(R, k)) end end
  for R = 1, 41, 10 do test("throwaway_R" .. R, true, P_throw(R)) end
  -- standing-start openers then run
  local function P_open(first, n)
    return function() return function(c) if c.t <= n then return first(c) end return F end end
  end
  test("open_jumpF", true, P_open(function(c) return F + (c.t == 1 and J or 0) end, 1))
  test("open_jumpF", false, P_open(function(c) return F + (c.t == 1 and J or 0) end, 1))
  test("open_hopkick_dfja", false, P_open(function(c) return (c.t == 1) and (F + D + J + A) or F end, 1))
  test("open_forcerun_dfj", false, P_open(function(c) return (c.t == 1) and (F + D + J) or F end, 1))
  test("open_forcerun_dfj", true, P_open(function(c) return (c.t == 1) and (F + D + J) or F end, 1))
  test("open_stab", true, P_open(function(c) return (c.t == 1) and A or 0 end, 24))
  -- ranking
  table.sort(results, function(a, b) return a.f600 < b.f600 end)
  for i = 1, math.min(25, #results) do
    local r = results[i]
    lab.note(("RANK %2d %-34s %s fly600=%d avg=%.3f std600=%d"):format(i, r.name, r.armed and "A" or "U", r.f600, 600 / r.f600, r.s600))
  end
end
