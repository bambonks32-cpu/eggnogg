-- MAP=maps/hzD. Mine col 20 (cx 856) at the foot of a wall (col 21, face x=864) or in a shaft.
-- Policy: placed on the mine after the trigger, hold right (toward wall) throughout, ground jump at blast-k,
-- then wall jump i pressed on the first tick vy >= th_i (i = 1..3).
return function(lab)
  local C = lab.include("common")
  local CX, FL = 856, 143.85
  local function frz() lab.poke(1, 0x0D, "i8", 120) end
  local function build(kind, N)
    if kind == "wall" then C.box(21, 9 - N, 21, 8, C.SOLID)
    elseif kind == "shaft1" then C.box(19, 2, 19, 8, C.SOLID) C.box(21, 2, 21, 8, C.SOLID) C.box(19, 2, 21, 9 - N - 1, C.EMPTY)
    elseif kind == "shaft2" then C.box(18, 9 - N, 18, 8, C.SOLID) C.box(21, 9 - N, 21, 8, C.SOLID) end
  end
  local function trial(kind, N, x, k, th, dir)
    lab.reset() C.park(lab, 1)
    C.set(22, 9, C.SOLID) C.set(24, 9, C.SOLID)
    build(kind, N)
    lab.place(0, { x = 700, facing = 1, sword = false })
    lab.run(20, nil, nil, { log = false, each = frz })
    C.trigger(CX, 150)
    lab.place(0, { x = x, y = FL, vx = 0, vy = 0, facing = 1 })
    local J = 45 - k
    local presses, prev, r = 0, false, { miny = 999 }
    local top = 144 - 16 * N
    lab.run(45 + 160, function(t, L)
      local p = L.p(0)
      local s = dir or "right"
      local press = false
      if t == J then press = true
      elseif t > J and presses >= 1 and presses <= 3 and not prev and not p.grounded and th[presses] and p.vy >= th[presses] then press = true end
      if press then presses = presses + 1 end
      prev = press
      return press and (s .. "+jump") or s
    end, nil, { log = false, each = function(t)
      frz()
      local p = lab.p(0)
      if not r.dead and p.dead then r.dead = t end
      if p.y < r.miny then r.miny = p.y end
      if not r.mount and p.grounded and p.y <= top + 0.5 and t > J then r.mount = t - 45 end
    end, stop = function(t) return r.dead or r.mount end })
    r.h = FL - r.miny
    return r
  end
  local THS = { -2.0, -1.5, -1.0, -0.5, 0.0, 0.5, 1.0 }
  local function search(kind, N, x, ks, label)
    local best, bestmount = nil, nil
    local hist = {}
    for _, k in ipairs(ks) do
      for _, a in ipairs(THS) do for _, b in ipairs(THS) do for _, c in ipairs(THS) do
        local r = trial(kind, N, x, k, { a, b, c })
        if not r.dead then
          if not best or r.h > best.h then best = { h = r.h, k = k, th = { a, b, c } } end
          if r.mount and (not bestmount or r.mount < bestmount.t) then bestmount = { t = r.mount, k = k, th = { a, b, c }, h = r.h } end
          if r.mount then hist[k] = (hist[k] or 0) + 1 end
        end
      end end end
    end
    local hs = {} for _, k in ipairs(ks) do hs[#hs + 1] = ("k%d:%d"):format(k, hist[k] or 0) end
    lab.note(("%s N=%d x=%.0f: max feet height %.1f (k=%d th %s); mount %s; mounting combos per k: %s"):format(label, N, x,
      best and best.h or -1, best and best.k or -1, best and table.concat(best.th, ",") or "-",
      bestmount and ("FIRST at blast+%d (k=%d th %s)"):format(bestmount.t, bestmount.k, table.concat(bestmount.th, ",")) or "NEVER",
      table.concat(hs, " ")))
  end
  lab.section("W1 wall at the mine's foot")
  local ks = { 7, 8, 9, 10, 11, 12, 13 }
  for _, N in ipairs({ 4, 5, 6, 7 }) do search("wall", N, 857.5, ks, "wall") end
  lab.section("W2 plain wall jumps from the same spot, mine erased (control)")
  -- control: no mine (trigger far away is not possible; use a wall with the mine erased)
  do
    local function ctrl(N)
      local bestmount, besth = nil, 0
      for _, a in ipairs(THS) do for _, b in ipairs(THS) do for _, c in ipairs(THS) do
        lab.reset() C.park(lab, 1)
        C.set(20, 9, C.SOLID) C.set(22, 9, C.SOLID) C.set(24, 9, C.SOLID)
        build("wall", N)
        lab.place(0, { x = 857.5, facing = 1, sword = false }) lab.run(20, nil, nil, { log = false, each = frz })
        local presses, prev, miny, mount = 0, false, 999, nil
        local th = { a, b, c }
        lab.run(160, function(t, L)
          local p = L.p(0) local press = false
          if t == 1 then press = true
          elseif presses >= 1 and presses <= 3 and not prev and not p.grounded and p.vy >= th[presses] then press = true end
          if press then presses = presses + 1 end prev = press
          return press and "right+jump" or "right" end, nil, { log = false, each = function(t)
            frz() local p = lab.p(0) if p.y < miny then miny = p.y end
            if not mount and t > 2 and p.grounded and p.y <= 144 - 16 * N + 0.5 then mount = t end end,
          stop = function() return mount ~= nil end })
        besth = math.max(besth, FL - miny)
        if mount and (not bestmount or mount < bestmount) then bestmount = mount end
      end end end
      lab.note(("control wall N=%d (no mine): max feet height %.1f, mount %s"):format(N, besth, tostring(bestmount)))
    end
    ctrl(4) ctrl(5)
  end
  lab.section("W3 shafts")
  for _, N in ipairs({ 5, 6, 7 }) do search("shaft1", N, 856, ks, "shaft1 (1 wide, mine at bottom)") end
  for _, N in ipairs({ 5, 6, 7 }) do search("shaft2", N, 857.5, ks, "shaft2 (2 wide cols 19-20, mine col 20)") end
end
