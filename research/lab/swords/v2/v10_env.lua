local C
return function(lab)
  C = lab.include("common"); C.setup(lab)
  local env = lab.env and lab.env.name or "arena"
  local S = lab.spots or {}
  -- placements: function(gap) -> ax, ay, af, dx, dy, df
  local P = {}
  P.open = function(g) return 760, nil, 1, 760 + g, nil, -1 end
  if env == "walls" then
    P.def_cornered = function(g) local d = 960 + 6.5; return d + g, nil, -1, d, nil, 1 end
    P.atk_cornered = function(g) local a = 960 + 6.5; return a, nil, 1, a + g, nil, -1 end
    P.atk_on_step1 = function(g) return 588, 127.85, 1, 588 + g, 143.85, -1 end
    P.def_on_step1 = function(g) return 564 - g, 143.85, 1, 564, 127.85, -1 end
    P.atk_on_step2 = function(g) return 652, 111.85, 1, 652 + g, 143.85, -1 end
  elseif env == "ledges" then
    P.def_back_to_pit = function(g) local d = 720 + 4; return d + g, nil, -1, d, nil, 1 end
    P.atk_back_to_pit = function(g) local a = 720 + 4; return a, nil, 1, a + g, nil, -1 end
    P.def_on_island = function(g) local d = 624; return d + g, nil, -1, d, nil, 1 end
    P.on_plat3 = function(g) return 899, 111.85, 1, 899 + g, 111.85, -1 end
  elseif env == "ceilings" then
    P.in_c1 = function(g) return 566, nil, 1, 566 + g, nil, -1 end
    P.in_c2 = function(g) return 662, nil, 1, 662 + g, nil, -1 end
    P.in_c3 = function(g) return 870, nil, 1, 870 + g, nil, -1 end
  end
  local names = {}
  for k in pairs(P) do names[#names+1] = k end
  table.sort(names)
  local function setup(pl, g, A, o)
    o = o or {}
    local ax, ay, af, dx, dy, df = P[pl](g)
    local D = 1 - A
    lab.reset()
    lab.place(A, { x = ax, y = ay, facing = af, sword = true })
    lab.place(D, { x = dx, y = dy, facing = df, sword = o.dsword ~= false })
    if ay then lab.poke(A, 0x28, "f32", ay) end
    if dy then lab.poke(D, 0x28, "f32", dy) end
    local pre = {}
    pre[A] = o.apre or ""; pre[D] = o.dpre or ""
    lab.run(20, pre[0], pre[1], { log=false })
    return A, D
  end
  local function inputs(A, ia, id) if A == 0 then return ia, id end return id, ia end
  local function res(r, A)
    local ad, dd = r.d1, r.d0
    if A == 0 then ad, dd = r.d0, r.d1 end
    local s = (dd and ("K" .. dd) or "") .. (ad and ("X" .. ad) or "")
    local al, dl = r.l1, r.l0
    if A == 0 then al, dl = r.l0, r.l1 end
    if dl then s = s .. "dD" end
    if al then s = s .. "dA" end
    if s == "" then
      local fa, fd = r.fs1, r.fs0
      if A == 0 then fa, fd = r.fs0, r.fs1 end
      s = (fd and "uD" or "") .. (fa and "uA" or "")
      if s == "" then s = "." end
    end
    return s
  end
  local fwd = function(A) local ax = lab.p(A).x; local dx = lab.p(1-A).x; return (dx > ax) and "right" or "left" end
  lab.section("ENV " .. env .. ": core interactions per placement; attacker = p0 / p1 (A0/A1)")
  for _, pl in ipairs(names) do
    for _, A in ipairs({ 0, 1 }) do
      local out = {}
      for _, g in ipairs({ 20, 30, 40 }) do
        setup(pl, g, A, { dpre = "up" })
        local ia, id = inputs(A, C.taps("", {1}), "up")
        out[#out+1] = ("stab-mid-vs-up@%d=%s"):format(g, res(C.go(50, ia, id), A))
      end
      setup(pl, 30, A)
      local dx0 = lab.p(1 - A).x
      local ia, id = inputs(A, C.taps("", {1}), "")
      local r = C.go(40, ia, id)
      out[#out+1] = ("block@30=%s push=%.1f"):format(res(r, A), lab.p(1 - A).x - dx0)
      -- press disarm, then follow-up stab at 31 holding toward
      setup(pl, 20, A)
      local f = fwd(A)
      ia, id = inputs(A, function(t) if t <= 3 then return (t == 3) and "up+attack" or "up" end; if t == 31 then return "attack" end; return "" end, "")
      r = C.go(100, ia, id)
      local sw = C.loose_swords()
      out[#out+1] = ("pressdisarm=%s sword=%s Dx=%.0f Dy=%.0f"):format(res(r, A), sw[1] and ("%.0f,%.0f"):format(sw[1].x, sw[1].y) or "-", lab.p(1-A).x, lab.p(1-A).y)
      -- walk skewer: attacker walks forward with up into mid
      setup(pl, 40, A)
      f = fwd(A)
      ia, id = inputs(A, "up+" .. f, "")
      out[#out+1] = ("walkup-into-mid=%s"):format(res(C.go(60, ia, id), A))
      -- jump + air stab (tap) at the defender from 50
      setup(pl, 50, A)
      f = fwd(A)
      ia, id = inputs(A, function(t) local s = f; if t == 1 then s = s .. "+jump" end; if t == 3 then s = s .. "+attack" end; return s end, "")
      out[#out+1] = ("jumpstab@50=%s"):format(res(C.go(60, ia, id), A))
      -- defender unarmed: stab at 30
      setup(pl, 30, A, { dsword = false })
      ia, id = inputs(A, C.taps("", {1}), "")
      out[#out+1] = ("vsUnarmed@30=%s"):format(res(C.go(40, ia, id), A))
      lab.note(("%-16s A%d: %s"):format(pl, A, table.concat(out, "  ")))
    end
  end
end
