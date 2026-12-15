-- c2 (map box: walls x<544 and x>=1040, ceiling y<32, floor 144): sword vs sword, fine self-catch of the wall
-- rebound, bank shots into a guard's back, respawn invulnerability vs swords.
local T, F
local WALL = 1040

local function ranges(list)
  -- list of {k, tag}: compress consecutive k with the same tag -> "tag k1-k2"
  local out, cur = {}, nil
  for _, e in ipairs(list) do
    if cur and cur.tag == e[2] and e[1] == cur.b + 1 then cur.b = e[1]
    else
      if cur then out[#out + 1] = cur end
      cur = { a = e[1], b = e[1], tag = e[2] }
    end
  end
  if cur then out[#out + 1] = cur end
  local s = {}
  for _, c in ipairs(out) do s[#s + 1] = c.tag .. (c.a == c.b and tostring(c.a) or (c.a .. "-" .. c.b)) end
  return table.concat(s, " ")
end

local function aimseg(P, a)
  if a == "N" then return nil end
  local d = a:sub(1, 1) == "U" and "up" or "down"
  local n = tonumber(a:sub(2)) or 5
  return { P + 15 - n, P + 14, d }
end
local THROWS = {
  { "sN", 12, "N", "s" }, { "sU1", 12, "U1", "s" }, { "sU2", 12, "U2", "s" }, { "sU3", 12, "U3", "s" }, { "sU4", 12, "U4", "s" }, { "sU", 12, "U", "s" },
  { "sD1", 12, "D1", "s" }, { "sD2", 12, "D2", "s" }, { "sD", 12, "D", "s" },
  { "rN", 21, "N", "r" }, { "rU2", 21, "U2", "r" }, { "j2N", 2, "N", "j" }, { "j10N", 10, "N", "j" }, { "j18N", 18, "N", "j" }, { "j26N", 26, "N", "j" },
  { "j10U2", 10, "U2", "j" }, { "j18D", 18, "D", "j" },
}
local function segs_for(th)
  local P = th[2]
  local s
  if th[4] == "s" then s = { {P - 1, P + 14, "right"} }
  elseif th[4] == "r" then s = { {1, P + 14, "right"} }
  else s = { {1, 1, "jump"} } end
  s[#s + 1] = { P, P + 19, "attack" }
  local a = aimseg(P, th[3]); if a then s[#s + 1] = a end
  return s, P
end
local function segfn(s)
  return function(t)
    local m = {}
    for _, g in ipairs(s) do if t >= g[1] and t <= g[2] then m[#m + 1] = g[3] end end
    return table.concat(m, "+")
  end
end

return function(lab)
  T = lab.include("tl"); F = T.F
  local function park()
    lab.reset()
    lab.place(0, { x = 560, facing = -1, sword = true })
    lab.place(1, { x = 600, facing = 1, sword = true })
    T.clear_swords(lab)
    lab.run(5, nil, nil, { log = false })
  end
  local function sw(x, y, vx, vy)
    local p = lab.spawn_sword(x, y, vx, vy, 0); lab.poke(p, 0x89, "u8", 0); return p
  end
  local function first_change(ptr, vx0, vy0, n)
    local res, last = nil, T.sread(lab, ptr)
    return function(t)
      local s = T.sread(lab, ptr)
      if not res and s.active ~= 0 and (math.abs(s.vx - last.vx) > 0.01 or math.abs(s.vy - last.vy - 0.075) > 0.01) then
        res = F("t%d@%.0f,%.0f %.2f,%.2f>%.2f,%.2f", t, s.x, s.y, last.vx, last.vy, s.vx, s.vy)
      end
      last = s
    end, function() return res or "none" end
  end

  ------------------------------------------------------------------ H sword vs sword (clean air, y 80)
  lab.section("H sword vs sword")
  for _, c in ipairs({ { 4, -4, 0 }, { 4, -4, 2 }, { 4, -4, 4 }, { 4, -4, 6 }, { 4, -4, 8 }, { 4, -4, 10 },
                       { 4, -0.5, 0 }, { 4, -1, 0 }, { 4, -1.4, 0 }, { 4, -1.5, 0 }, { 4, -2, 0 }, { 4, -3, 0 }, { 2, -1, 0 }, { 1.3, -1.3, 0 } }) do
    park()
    local a = sw(780, 80, c[1], 0)
    local b = sw(920, 80 + c[3], c[2], 0)
    local fa, ra = first_change(a); local fb, rb = first_change(b)
    lab.run(60, nil, nil, { log = false, each = function(t) fa(t); fb(t) end })
    lab.note(F("H2 A vx %.1f vs B vx %.1f dy %d: A %s | B %s", c[1], c[2], c[3], ra(), rb()))
  end
  -- crossing paths: A horizontal, B falling through its path
  for _, dx in ipairs({ -8, -4, 0, 4, 8 }) do
    park()
    local a = sw(780, 80, 4, 0)
    local b = sw(880 + dx, 30 + 10, 0, 2)
    local fa, ra = first_change(a); local fb, rb = first_change(b)
    lab.run(60, nil, nil, { log = false, each = function(t) fa(t); fb(t) end })
    lab.note(F("H5 cross A vx4 vs B falling vy2 dx %d: A %s | B %s", dx, ra(), rb()))
  end
  -- into a lying sword at 900 (y 150) at different heights
  for _, c in ipairs({ { 1.5, 146 }, { 3, 146 }, { 5, 146 }, { 3, 143 }, { 3, 140 }, { 3, 136 } }) do
    park()
    local q = sw(900, 140, 0, 0)
    lab.run(30, nil, nil, { log = false })
    local a = sw(840, c[2], c[1], 0)
    local fa, ra = first_change(a); local fq, rq = first_change(q)
    lab.run(60, nil, nil, { log = false, each = function(t) fa(t); fq(t) end })
    local s, sq = T.sread(lab, a), T.sread(lab, q)
    lab.note(F("H1 flyer vx %.1f y %d into a lying sword at 900: flyer %s end %.0f | lying %s end %.0f,%.0f", c[1], c[2], ra(), s.x, rq(), sq.x, sq.y))
  end

  ------------------------------------------------------------------ S self-catch of the wall rebound (fine)
  local function trial(th, x, o)
    o = o or {}
    lab.reset()
    lab.place(0, { x = x, facing = 1, sword = true })
    if o.tx then lab.place(1, { x = o.tx, facing = o.tf or -1, sword = true }) else lab.place(1, { x = 560, facing = -1, sword = true }) end
    T.clear_swords(lab)
    lab.run(10, nil, nil, { log = false })
    local s, P = segs_for(th)
    local base = segfn(s)
    local in0 = base
    if o.after then in0 = function(t) local b = o.after(t - P); if b then return b end; return base(t) end end
    local w = T.watch(lab, 0)
    lab.run(o.n or 260, in0, o.tin, { log = false, each = w.each,
      stop = function(t) return (w.deaths[0] or w.deaths[1]) and t > math.max(w.deaths[0] or 0, w.deaths[1] or 0) + 2 end })
    return w, P
  end
  lab.section("S self-catch of the wall rebound (sN, idle until a jump at press+k)")
  for _, hold in ipairs({ "", "right" }) do
    for _, d in ipairs({ 30, 40, 50, 60, 70, 80, 90, 100, 110, 120, 130, 140, 160 }) do
      local l = {}
      for k = 16, 110 do
        local w, P = trial(THROWS[1], WALL - d, { after = function(t)
          if t == k then return "jump" .. (hold ~= "" and ("+" .. hold) or "") end
          if t > k and hold ~= "" then return hold end
          if t > 15 then return "" end end })
        local tag
        if w.deaths[0] then tag = "X" elseif lab.p(0).sword then tag = "C" else tag = "." end
        l[#l + 1] = { k, tag }
      end
      lab.note(F("S hold '%s' d %d: %s", hold, d, ranges(l)))
    end
  end
  -- catch tick and what the catcher can do next: d 80 / 50 best k, then air throw back at the wall
  ------------------------------------------------------------------ W bank shots into a guard's back
  lab.section("W bank shot: target at the wall (gap g) facing the thrower, guard; thrower D px away")
  local guards = { { "mid", nil }, { "up", "up" }, { "down", "down" }, { "unarmed-idle", nil, true } }
  for _, gd in ipairs(guards) do
    for _, D in ipairs({ 100, 160, 220 }) do
      local rows = {}
      local hdr = {}
      for _, g in ipairs({ 6, 16, 32, 48 }) do hdr[#hdr + 1] = "g" .. g end
      lab.table(F("W %s guard, thrower %d px from the target: K<t>f/b (front/back kill, w=wall bounces before), B=blocked, X=thrower died, .", gd[1], D),
        (function() local o = {} for k, v in ipairs(THROWS) do o[k] = v[1] end return o end)(), hdr, function(_, gs, r)
          local g = tonumber(gs:sub(2))
          local tx = WALL - g
          local w, P = trial(THROWS[r], tx - D, { tx = tx, tf = -1, tin = gd[2] and (gd[2]) or nil, n = 300 })
          if gd[3] then -- unarmed target
          end
          local walls, blocked = 0, false
          for k = 2, #w.trace do
            local a, b = w.trace[k - 1], w.trace[k]
            if a.vx > 0 and b.vx < 0 and b.x > tx + 2 then walls = walls + 1 end
            if a.vx > 0 and b.vx <= 0 and b.x <= tx + 2 and (not w.deaths[1] or b.t < w.deaths[1]) then blocked = true end
          end
          local cell = ""
          if w.deaths[1] then
            local dir = "?"
            for _, e in ipairs(w.trace) do if e.t == w.deaths[1] - 1 then dir = e.vx < 0 and "b" or "f" end end
            cell = "K" .. (w.deaths[1] - P) .. dir .. (walls > 0 and ("w" .. walls) or "")
          elseif blocked then cell = "B" end
          if w.deaths[0] then cell = cell .. "X" end
          return cell == "" and "." or cell
        end, { corner = "throw" })
    end
  end

  ------------------------------------------------------------------ R respawn invulnerability vs swords
  lab.section("R respawn invulnerability")
  park()
  lab.place(1, { x = 900, facing = -1, sword = true }); lab.run(5, nil, nil, { log = false })
  local base = lab.save()
  lab.kill(1)
  local rt, rx
  local inv = {}
  lab.run(260, nil, nil, { log = false, each = function(t)
    local p = lab.p(1)
    if not rt and not p.dead and t > 5 then rt = t; rx = F("%.1f,%.1f st%d f%d sw%s", p.x, p.y, p.state, p.facing, tostring(p.sword)) end
    if rt and t - rt < 40 then inv[#inv + 1] = lab.peek(1, 0x7C, "u8") end
  end })
  lab.note(F("R0 p1 killed at 900: alive again at t%d at %s; 0x7C from then: %s", rt or -1, rx or "?", table.concat(inv, ",")))
  if rt then
    for _, from in ipairs({ "front", "back", "above" }) do
      local l = {}
      for k = -2, 30 do
        lab.load(base); lab.kill(1)
        lab.run(rt + k - 3, nil, nil, { log = false })
        local p = lab.p(1)
        local x0, y0, vx, vy
        if from == "front" then x0, y0, vx, vy = p.x - 12 * (p.facing == 0 and -1 or p.facing), p.y - 2, 4 * (p.facing == 0 and -1 or p.facing), 0
        elseif from == "back" then x0, y0, vx, vy = p.x + 12 * (p.facing == 0 and -1 or p.facing), p.y - 2, -4 * (p.facing == 0 and -1 or p.facing), 0
        else x0, y0, vx, vy = p.x, p.y - 14, 0, 4 end
        local ptr = sw(x0, y0, vx, vy)
        local died
        local contact
        lab.run(12, nil, nil, { log = false, each = function(t)
          if lab.p(1).dead and not died then died = t end
          local s = T.sread(lab, ptr)
          if not contact and s.active ~= 0 and math.abs(s.x - lab.p(1).x) < 3 then contact = F("%.2f", s.vx) end
        end })
        l[#l + 1] = { k, died and "K" or "." }
      end
      lab.note(F("R1 sword from the %s, spawned 3 ticks before respawn+k (arrives about respawn+k): %s", from, ranges(l)))
    end
  end
end
