-- session 2, part C1: catching your own sword off a wall (MAP=maps/box9: walls at x 544 / 1040, ceiling 112 px up)
return function(lab)
  local C = lab.include("common")
  local F = C.F
  C.reset(lab)
  local S0 = lab.save()
  local WALL = 1040
  local AIMS = { N = 0, U1 = 1, U2 = 2, U3 = 3, U = 5, D1 = -1, D2 = -2, D3 = -3, D = -5 }
  -- throw spec for P0 facing right. kind: stand | run | jump2 | jump10 | jump18 ; returns press tick
  local function spec(kind, aim)
    local s, press
    if kind == "stand" then s = { { 1, 1, "right" } }; press = 2
    elseif kind == "run" then s = { { 1, 20, "right" } }; press = 12
    else local jt = tonumber(kind:sub(5)); s = { { 1, 1, "jump" } }; press = 1 + jt end
    s[#s + 1] = { press, press + 16, "attack" }
    if kind ~= "stand" and kind ~= "run" then end
    if kind == "stand" then s[#s + 1] = { press, press + 14, "right" } end
    local n = AIMS[aim]
    if n > 0 then s[#s + 1] = { press + 15 - n, press + 14, "up" } elseif n < 0 then s[#s + 1] = { press + 15 + n, press + 14, "down" } end
    return s, press
  end
  local function setup(d, kind)
    lab.load(S0)
    local x = WALL - d
    if kind == "run" then x = x - 20 end -- the run covers ~20 px before the press (approx: d is measured at the press below)
    lab.place(0, { x = x, sword = true, facing = 1 }); lab.place(1, { x = 560, sword = true, facing = 1 })
    C.q(lab, 12)
  end
  -- free flight: no response after the throw
  local function free(d, kind, aim)
    setup(d, kind)
    local s, press = spec(kind, aim)
    local r = { press = press }
    local swp
    lab.run(260, s, nil, { log = false, each = function(t, lab)
      local p = lab.p(0)
      if not p.sword and not r.rel then r.rel = t; r.px = p.x
        for _, sw in ipairs(C.swords(lab)) do swp = sw.ptr end end
      if swp and lab.peek(swp, 0, "u8") ~= 0 then
        local w = C.sread(lab, swp)
        if not r.wall and w.vx < 0 then r.wall = t; r.wy = w.y end
        if r.wall and not r.back and w.x <= p.x + 6 then r.back = t; r.bh = p.y - w.y; r.bv = math.sqrt(w.vx * w.vx + w.vy * w.vy) end
        r.restx = w.x; r.lie = w.lie
      end
      if p.dead and not r.dead then r.dead = t end
    end, stop = function(t, lab) return r.dead ~= nil end })
    return r
  end
  local function ranges(list)
    local out, a, b = {}, nil, nil
    for _, k in ipairs(list) do
      if a and k == b + 1 then b = k else if a then out[#out + 1] = (a == b) and tostring(a) or (a .. "-" .. b) end; a, b = k, k end
    end
    if a then out[#out + 1] = (a == b) and tostring(a) or (a .. "-" .. b) end
    return #out > 0 and table.concat(out, ",") or "none"
  end
  -- catch: jump press at k (ticks after the press), hold = none/toward/away from k on
  local function catch(d, kind, aim, k, hold, again)
    setup(d, kind)
    local s, press = spec(kind, aim)
    local jk = press + k
    s[#s + 1] = { jk, jk, "jump" }
    if hold == "toward" then s[#s + 1] = { press + 17, 400, "right" } elseif hold == "away" then s[#s + 1] = { press + 17, 400, "left" } end
    local r = {}
    local rel
    lab.run(220, function(t)
      local b = {}
      for _, seg in ipairs(s) do if t >= seg[1] and t <= seg[2] then b[#b + 1] = seg[3] end end
      if again and r.c and t >= r.c + 1 and t <= r.c + 20 then b[#b + 1] = "attack" end
      return table.concat(b, "+")
    end, nil, { log = false, each = function(t, lab)
      local p = lab.p(0)
      if not p.sword and not rel then rel = t end
      if rel and p.sword and not r.c then r.c = t; r.cx = p.x; r.cy = p.y; r.air = not p.grounded; r.cst = C.sname(lab, 0) end
      if r.c and again and not p.sword and not r.rel2 then r.rel2 = t; r.air2 = not p.grounded end
      if r.c and again and C.sname(lab, 0) == "throw" and not r.w2 then r.w2 = t; r.w2air = not p.grounded end
      if p.dead and not r.dead then r.dead = t end
    end, stop = function(t, lab) return r.dead or (r.c and (not again or r.rel2)) end })
    return r
  end

  local kinds = {
    { "stand", { "N", "U1", "U2", "U3", "U", "D1", "D2", "D3", "D" } },
    { "run", { "N", "U1", "D2", "D" } },
    { "jump2", { "N", "U1", "D2" } },
    { "jump10", { "N", "U1", "D2" } },
    { "jump18", { "N", "U1", "D2" } },
  }
  for _, kd in ipairs(kinds) do
    local kind = kd[1]
    lab.section("boomerang " .. kind)
    for _, aim in ipairs(kd[2]) do
      for d = 32, 200, 16 do
        local fr = free(d, kind, aim)
        local line = F("%s %-3s d%3d (at release %.0f): rel %s wall %s back@%s h%.0f v%.2f | idle %s rest %.0f", kind, aim, d, fr.px and (WALL - fr.px) or -1, tostring(fr.rel and fr.rel - fr.press), tostring(fr.wall and fr.wall - fr.press),
          tostring(fr.back and fr.back - fr.press), fr.bh or -1, fr.bv or -1, fr.dead and ("DIES+" .. (fr.dead - fr.press)) or "safe", fr.restx or -1)
        local parts = {}
        local firstc
        for _, hold in ipairs({ "none", "toward" }) do
          local cs = {}
          for k = 16, 130 do
            local r = catch(d, kind, aim, k, hold)
            if r.c and not r.dead then cs[#cs + 1] = k; if not firstc then firstc = { k = k, hold = hold, r = r } end end
          end
          parts[#parts + 1] = hold .. " C k" .. ranges(cs)
        end
        line = line .. " | " .. table.concat(parts, " ; ")
        if firstc then
          local r = catch(d, kind, aim, firstc.k, firstc.hold, true)
          line = line .. F(" | e.g. k%d %s: caught +%d at x%.0f h%.0f %s, rethrow wind-up %s release %s%s", firstc.k, firstc.hold, r.c and r.c - 0 or -1, r.cx or 0, r.cy and (143.85 - r.cy) or 0,
            r.air and "AIR" or "GROUND", tostring(r.w2), tostring(r.rel2), r.dead and (" died " .. r.dead) or "")
        end
        lab.note(line)
      end
    end
  end
end
