-- MAP=maps/hzD. Mine col 20 only (centre x 856, tile 848..864). A: standing jump grid dx x k x dir.
-- B: running arrival on a remotely lit mine (blast tick B, jump k before), time to x=1000.
return function(lab)
  local C = lab.include("common")
  local CX, FL = 856, 143.85
  local function frz() lab.poke(1, 0x0D, "i8", 120) end
  local function setup(x, mines)
    lab.reset() C.park(lab, 1)
    if not mines then C.set(22, 9, C.SOLID) C.set(24, 9, C.SOLID) end
    lab.place(0, { x = x, facing = 1, sword = false })
    lab.run(20, nil, nil, { log = false, each = frz })
  end
  -- A ---------------------------------------------------------------
  local function trialA(dx, k, dir)
    setup(CX + dx)
    C.trigger(CX, 150)
    local J = k and (45 - k) or nil
    local r = { miny = 999 }
    local v44
    local inp = function(t)
      local s = ""
      if J and t == J then s = "jump" end
      if dir and J and t >= J and not r.land then s = s .. "+" .. dir end
      return s
    end
    lab.run(45 + 110, inp, nil, { log = false, each = function(t)
      frz()
      local p = lab.p(0)
      if t == 44 then v44 = { p.vx, p.vy } end
      if t == 45 then r.dvx, r.dvy = p.vx - v44[1], p.vy - v44[2] - 0.15 r.vx, r.vy = p.vx, p.vy r.h45 = FL - p.y end
      if not r.dead and p.dead then r.dead = t end
      if t >= 45 and not r.dead and p.y < r.miny then r.miny = p.y end
      if t > 45 and not r.land and p.grounded and not r.dead then r.land = t r.lx = p.x end
    end, stop = function(t) return r.land and t > r.land + 1 or (r.dead and t > 46) end })
    r.apex = FL - r.miny
    return r
  end
  local dxs = lab.range(0, 34, 2)
  local ks = lab.range(0, 40, 1)
  local cache = {}
  local function A(dx, k, dir)
    local key = dx .. ":" .. tostring(k) .. ":" .. tostring(dir)
    if not cache[key] then cache[key] = trialA(dx, k, dir) end
    return cache[key]
  end
  local kcols = { "none" } for _, k in ipairs(ks) do kcols[#kcols + 1] = k end
  local function kk(k) return k ~= "none" and k or nil end
  lab.section("A1 apex")
  lab.table("A1 apex px above floor after the blast (no direction). K = blast kill, k = died later. cols = jump pressed k ticks before blast", dxs, kcols, function(dx, k)
    local r = A(dx, kk(k), nil)
    if r.dead and r.dead <= 46 then return "K" elseif r.dead then return "k" end
    return ("%.0f"):format(r.apex) end, { corner = "dx\\k" })
  lab.table("A2 apex holding right (away) from the jump tick", dxs, kcols, function(dx, k)
    local r = A(dx, kk(k), "right")
    if r.dead and r.dead <= 46 then return "K" elseif r.dead then return "k" end
    return ("%.0f"):format(r.apex) end, { corner = "dx\\k" })
  lab.table("A3 landing x minus mine centre, holding right", dxs, kcols, function(dx, k)
    local r = A(dx, kk(k), "right")
    if r.dead then return "D" end
    return r.lx and ("%.0f"):format(r.lx - CX) or "-" end, { corner = "dx\\k" })
  lab.table("A4 landing tick after the blast, holding right", dxs, kcols, function(dx, k)
    local r = A(dx, kk(k), "right")
    if r.dead then return "D" end
    return r.land and tostring(r.land - 45) or "-" end, { corner = "dx\\k" })
  lab.table("A5 velocity right after the blast (vx,vy), holding right", dxs, kcols, function(dx, k)
    local r = A(dx, kk(k), "right")
    if r.dead and r.dead <= 46 then return "K" end
    return ("%.1f,%.1f"):format(r.vx, r.vy) end, { corner = "dx\\k" })
  lab.table("A6 feet height at the blast tick (px), holding right", dxs, kcols, function(dx, k)
    local r = A(dx, kk(k), "right")
    return ("%.0f"):format(r.h45 or -1) end, { corner = "dx\\k" })
  -- best per dx
  for _, dx in ipairs(dxs) do
    local bh, bk, bl, blk = -1, nil, -1, nil
    for _, k in ipairs(ks) do
      local r = A(dx, k, "right")
      if not r.dead then
        if r.apex > bh then bh, bk = r.apex, k end
        if r.lx and r.lx - CX > bl then bl, blk = r.lx - CX, k end
      end
    end
    lab.note(("A best dx=%d: apex %.1f at k=%s; farthest landing +%.1f at k=%s"):format(dx, bh, tostring(bk), bl, tostring(blk)))
  end
  -- B ---------------------------------------------------------------
  lab.section("B running arrival")
  local function trialB(B, k, mine)
    setup(540)
    if not mine then C.set(20, 9, C.SOLID) end
    local Tt = B - 45
    local J = k and (B - k) or nil
    local r = { miny = 999 }
    local inp = function(t)
      local s = "right"
      if J and t == J then s = s .. "+jump" end
      return s
    end
    local trig = false
    lab.run(400, inp, nil, { log = false, each = function(t)
      frz()
      if t == Tt and mine then C.trigger(CX, 150) end
      local p = lab.p(0)
      if t == B then r.xb = p.x r.vxb = p.vx end
      if t == B - 1 then r.xb1 = p.x end
      if not r.dead and p.dead then r.dead = t end
      if J and t >= J and p.y < r.miny then r.miny = p.y end
      if J and t > J + 1 and not r.land and p.grounded then r.land = t r.lx = p.x end
      if not r.fin and p.x >= 1000 then r.fin = t end
    end, stop = function(t) return r.fin or r.dead end })
    r.apex = FL - r.miny
    return r
  end
  -- baselines
  local base = trialB(150, nil, false)
  lab.note(("B base: plain run from 540 reaches 1000 at t=%s"):format(tostring(base.fin)))
  for _, B in ipairs({ 100, 120, 140 }) do local r = trialB(B, nil, false) lab.note(("B base x at tick %d = %.1f vx %.2f"):format(B, r.xb, r.vxb)) end
  local jb = {}
  for J = 80, 200, 10 do local r = trialB(J, 0, false) jb[#jb + 1] = ("J%d:%s"):format(J, tostring(r.fin)) end
  lab.note("B base with one running jump at tick J (no mine): " .. table.concat(jb, " "))
  local Bs = lab.range(96, 180, 2)
  local kc = { "none" } for k = 0, 36, 2 do kc[#kc + 1] = k end
  local cacheB = {}
  local function Bt(B, k) local key = B .. ":" .. tostring(k) if not cacheB[key] then cacheB[key] = trialB(B, kk(k), true) end return cacheB[key] end
  lab.table("B1 time to x=1000 (D = died); rows blast tick (player x at blast shown in B3); cols jump k before blast", Bs, kc, function(B, k)
    local r = Bt(B, k) if r.dead then return "D" end return tostring(r.fin) end, { corner = "B\\k" })
  lab.table("B2 apex of the jump", Bs, kc, function(B, k)
    local r = Bt(B, k) if r.dead then return "D" end if k == "none" then return "-" end return ("%.0f"):format(r.apex) end, { corner = "B\\k" })
  lab.table("B3 player x at blast minus mine centre / landing x minus centre", Bs, kc, function(B, k)
    local r = Bt(B, k) if r.dead then return "D" end return ("%.0f/%s"):format(r.xb - CX, r.lx and ("%.0f"):format(r.lx - CX) or "-") end, { corner = "B\\k" })
end
