-- session 2, part D: pickups in environments and during other systems (ENV=flat, tiles drawn at runtime)
return function(lab)
  local C = lab.include("common")
  local F = C.F
  local ffi = require("ffi")
  local mct = ffi.cast("uint8_t*(__cdecl*)(float,float)", 0x434b30)
  local SOLID, EMPTY = 1, 20
  local function tile(x, y, id) local p = mct(x, y); if p ~= nil then p[0] = id end end
  local function cx(c) return 528 + 16 * c end
  local function box(c0, c1, r0, r1, id) for c = c0, c1 do for r = r0, r1 do tile(cx(c) + 8, 16 * r + 8, id or SOLID) end end end
  C.reset(lab)
  local S0 = lab.save()
  local FL = 143.85
  local function park1() lab.place(1, { x = 560, sword = true, facing = 1 }) end
  local function ranges(list)
    local out, a, b = {}, nil, nil
    for _, k in ipairs(list) do
      if a and k == b + 1 then b = k else if a then out[#out + 1] = (a == b) and tostring(a) or (a .. "-" .. b) end; a, b = k, k end
    end
    if a then out[#out + 1] = (a == b) and tostring(a) or (a .. "-" .. b) end
    return #out > 0 and table.concat(out, ",") or "none"
  end
  local function duck(i, n) local s = { { 1, n or 4, "down" }, { 1, 1, "jump" } }; lab.run(n or 4, i == 0 and s or nil, i == 1 and s or nil, { log = false }) end

  -- E1. a sword at a ledge edge: block cols 18..22, rows 7..8 (top y 112, right edge x 896)
  lab.section("ledge edge")
  local EDGE, TOP = cx(23), 112
  local rows = {}
  for e = -10, 10 do
    lab.load(S0); box(18, 22, 7, 8); park1(); lab.place(0, { x = 700, sword = false }); C.q(lab, 5)
    local a = C.spawn(lab, EDGE + e, TOP - 2, 0, 0.5, 120)
    lab.run(80, nil, nil, { log = false })
    local s = C.sread(lab, a)
    rows[#rows + 1] = F("%+d:%s", e, s.active == 0 and "gone" or (s.y < 130 and F("top x%+.1f", s.x - EDGE) or F("floor x%+.1f", s.x - EDGE)))
  end
  lab.note("sword dropped at edge+e onto the block's top edge (x 896): " .. table.concat(rows, " "))
  -- pickup from the top by ducking, sword lying at edge-2 (on top)
  local okx = {}
  for px = EDGE - 24, EDGE + 4 do
    lab.load(S0); box(18, 22, 7, 8); park1()
    lab.place(0, { x = px, sword = false, from_y = 0 }); C.q(lab, 8)
    C.lying(lab, EDGE - 2, TOP - 0.15)
    if lab.p(0).y < 120 then duck(0) ; if lab.p(0).sword then okx[#okx + 1] = px - EDGE end end
  end
  lab.note("player on the block top ducks; sword lying at edge-2: works from feet x (edge-relative) " .. ranges(okx))
  -- slide off the ledge through a sword at edge - d
  local res = {}
  for _, d in ipairs({ 2, 6, 10, 14, 20, 30 }) do
    lab.load(S0); box(18, 22, 7, 8); park1()
    lab.place(0, { x = cx(18) + 4, sword = false, from_y = 0 }); C.q(lab, 8)
    C.lying(lab, EDGE - d, TOP - 0.15)
    local got
    lab.run(80, { { 1, 80, "right" }, { 9, 80, "down" }, { 9, 9, "jump" } }, nil, { log = false, each = function(t, lab) if lab.p(0).sword and not got then got = t .. "@" .. F("%.0f", lab.p(0).x - EDGE) end end })
    res[#res + 1] = F("d%d:%s", d, tostring(got))
  end
  lab.note("slide along the block top toward the edge, sword at edge-d: armed tick@x " .. table.concat(res, " "))
  -- landing on the floor next to a sword lying below the edge, buffered duck/slide on landing
  lab.section("landing pickups")
  for _, dir in ipairs({ "none", "right" }) do
    local row = {}
    for k = -14, 2 do
      lab.load(S0); park1()
      lab.place(0, { x = 760, sword = false, facing = 1 }); C.q(lab, 8)
      -- a standing jump lands on tick 37; sword lying where it lands (+0 for none, measured landing x for right)
      local lx = 760
      if dir == "right" then lx = 760 + 60 end
      C.lying(lab, lx + 4)
      local land, got
      local jt = 37 + k
      local spec = { { 1, 1, "jump" }, { math.max(2, jt - 3), 80, "down" }, { jt, jt, "jump" } }
      if dir == "right" then spec[#spec + 1] = { 1, 80, "right" } end
      lab.run(80, spec, nil, { log = false, each = function(t, lab)
        local p = lab.p(0)
        if t > 2 and p.grounded and not land then land = t end
        if p.sword and not got then got = t .. C.sname(lab, 0):sub(1, 1) end
      end })
      row[#row + 1] = F("%+d:%s(l%s)", k, tostring(got), tostring(land))
    end
    lab.note(F("jump (dir %s), down held from press-3, jump re-pressed at landing+k (sword at the landing spot): pickup tick %s", dir, table.concat(row, " ")))
  end
  -- air catch on the landing tick: floating sword at feet+4 spawned so that it is checked on tick t
  local row = {}
  for t0 = 30, 38 do
    lab.load(S0); park1(); lab.place(0, { x = 760, sword = false }); C.q(lab, 8)
    local got
    lab.run(45, { { 1, 1, "jump" } }, nil, { log = false, each = function(t, lab)
      if t == t0 then local p = lab.p(0); C.float(lab, p.x, p.y + p.vy + 0.15 + 4, 0, 0, 120) end
      if lab.p(0).sword and not got then got = t end
    end })
    row[#row + 1] = F("t%d:%s", t0 + 1, tostring(got))
  end
  lab.note("standing jump lands t37: floating sword 4 px under the feet for the check of tick t: caught " .. table.concat(row, " "))

  -- E2. one-tile pillar (col 20, row 8, top y 128): sword lying on top
  lab.section("pillar")
  local okp = {}
  for px = cx(20) - 8, cx(21) + 8, 2 do
    lab.load(S0); box(20, 20, 8, 8); park1()
    lab.place(0, { x = px, sword = false, from_y = 0 }); C.q(lab, 8)
    C.lying(lab, cx(20) + 8, 128 - 0.15)
    local onp = lab.p(0).y < 130
    duck(0)
    if lab.p(0).sword then okp[#okp + 1] = F("%d%s", px - cx(20), onp and "T" or "F") end
  end
  lab.note("sword on a one-tile pillar top (x 848..864): duck works from feet x (pillar-left-relative, T on top / F floor): " .. (#okp > 0 and table.concat(okp, " ") or "none"))
  -- jump onto the pillar onto the sword: any pickup?
  lab.load(S0); box(20, 20, 8, 8); park1(); lab.place(0, { x = cx(20) - 30, sword = false }); C.q(lab, 8)
  C.lying(lab, cx(20) + 8, 128 - 0.15)
  local g
  lab.run(60, { { 1, 1, "jump" }, { 1, 14, "right" } }, nil, { log = false, each = function(t, lab) if lab.p(0).sword and not g then g = t end end })
  lab.note("hop onto the pillar over the lying sword: armed " .. tostring(g) .. " (landed y " .. F("%.1f", lab.p(0).y) .. ")")

  -- E3. through a thin wall / floor
  lab.section("thin walls")
  local thin = {}
  for _, cfg in ipairs({ { "wall col 20 h1, player left at face-6, sword right at face+16+4", function() box(20, 20, 8, 8) end, cx(20) - 7, cx(21) + 4 },
                         { "wall col 20 h1, sword right touching", function() box(20, 20, 8, 8) end, cx(20) - 7, cx(21) + 1 } }) do
    lab.load(S0); cfg[2](); park1(); lab.place(0, { x = cfg[3], sword = false }); C.q(lab, 8)
    local a = C.lying(lab, cfg[4])
    lab.run(10, nil, nil, { log = false })
    duck(0)
    thin[#thin + 1] = cfg[1] .. ": " .. tostring(lab.p(0).sword) .. F(" (player x %.1f sword x %.1f)", lab.p(0).x, C.sread(lab, a).x)
  end
  -- platform 1 tile thick at row 7 (y 112..128): player on it, sword on the floor straight below
  lab.load(S0); box(18, 22, 7, 7); park1(); lab.place(0, { x = cx(20), sword = false, from_y = 0 }); C.q(lab, 8)
  C.lying(lab, cx(20))
  duck(0)
  thin[#thin + 1] = "player on a 1-tile platform, sword on the floor below: " .. tostring(lab.p(0).sword)
  for _, l in ipairs(thin) do lab.note(l) end

  -- E4. wall cling / wall jump catches: wall cols 25..26 rows 2..8 (face x 928)
  lab.section("wall")
  local FACE = cx(25)
  for _, mode in ipairs({ "hang", "walljump", "kick" }) do
    local okt = {}
    for t0 = 1, 30 do
      lab.load(S0); box(25, 26, 2, 8); park1(); lab.place(0, { x = FACE - 30, sword = false, facing = 1 }); C.q(lab, 8)
      -- jump toward the wall, hold toward to hang; mode walljump: press jump again on contact; kick: down+jump on contact
      local contact, got
      local tt
      lab.run(120, function(t)
        local b = "right"
        if t == 1 then b = "right+jump" end
        if contact and mode == "walljump" and t == contact + 8 then b = "jump" end
        if contact and mode == "kick" and t == contact + 8 then b = "down+jump" end
        if contact and mode ~= "hang" and t > contact + 8 then b = "" end
        return b
      end, nil, { log = false, each = function(t, lab)
        local p = lab.p(0)
        if not contact and p.x >= FACE - 7 and not p.grounded then contact = t end
        if contact and t == contact + 8 + t0 - 10 then C.float(lab, p.x - 2, p.y + p.vy + 4, 0, 0, 120); tt = t end
        if p.sword and not got then got = t end
      end })
      if got then okt[#okt + 1] = t0 - 10 end
    end
    lab.note(F("%s: floating sword placed 4 px under the feet at (action tick + k), k -9..20: caught for k %s", mode, ranges(okt)))
  end

  -- E5. stun: P1 kicks unarmed P0; a sword floating under P0's feet during the stun; P0 presses down+jump
  lab.section("stun and hitstop")
  local st = {}
  for k = 1, 40, 3 do
    lab.load(S0)
    lab.place(0, { x = 760, sword = false, facing = 1 }); lab.place(1, { x = 790, sword = false, facing = -1 }); C.q(lab, 8)
    local hit, got, a
    lab.run(80, function(t) if hit and t == hit + k then return "down+jump" end; return hit and t > hit + k and "down" or "" end,
      { { 1, 1, "attack" } }, { log = false, each = function(t, lab)
        if not hit and C.sname(lab, 0) == "stun" then hit = t; local p = lab.p(0); a = C.lying(lab, p.x + 3) end
        if lab.p(0).sword and not got then got = t end
      end })
    st[#st + 1] = F("k%d:%s", k, got and tostring(got - hit) or "-")
  end
  lab.note("P0 punched (stun), sword lying 3 px ahead, down+jump at stun+k: armed at stun+ " .. table.concat(st, " "))
  -- hitstop: P0 throws and kills P1; spare sword lying 4 px ahead of P0; P0 ducks on tick k after the kill
  local hs = {}
  for k = -2, 20 do
    lab.load(S0)
    lab.place(0, { x = 700, sword = true, facing = 1 }); lab.place(1, { x = 800, sword = false, facing = -1 }); C.q(lab, 8)
    local killt, got, sp
    lab.run(140, function(t)
      if t == 1 then return "right" end
      if t <= 17 then return "right+attack" end
      if killt and t == killt + k then return "down+jump" end
      if killt and t > killt + k then return "down" end
      return ""
    end, nil, { log = false, each = function(t, lab)
      if t == 30 and not sp then sp = C.lying(lab, lab.p(0).x + 4) end
      if lab.p(1).dead and not killt then killt = t end
      if lab.p(0).sword and t > 17 and not got then got = t end
    end })
    hs[#hs + 1] = F("%+d:%s", k, got and killt and tostring(got - killt) or "-")
  end
  lab.note("P0's throw kills P1 (kill tick K); P0 presses down+jump on K+k next to a spare sword: armed at K+ " .. table.concat(hs, " "))
  -- throw follow-through: floating sword under the thrower's feet during the recovery; down+jump pressed
  local fr = {}
  for k = 1, 16 do
    lab.load(S0); park1(); lab.place(0, { x = 760, sword = true, facing = 1 }); C.q(lab, 8)
    local got
    lab.run(60, function(t)
      if t == 1 then return "right" end
      if t <= 17 then return "right+attack" end
      if t == 17 + k then return "down+jump" end
      if t > 17 + k then return "down" end
      return ""
    end, nil, { log = false, each = function(t, lab)
      if t == 17 then C.lying(lab, lab.p(0).x + 3) end
      if lab.p(0).sword and t > 17 and not got then got = t end
    end })
    fr[#fr + 1] = F("+%d:%s", k, tostring(got))
  end
  lab.note("after a standing throw (release t17) a sword lies 3 px ahead; down+jump on release+k: armed tick " .. table.concat(fr, " "))

  -- E6. slide under / into an enemy throw (unarmed P0 slides at P1 who throws)
  lab.section("slide vs throws")
  for _, aim in ipairs({ "N", "D1", "D2", "D" }) do
    local out = {}
    for k = 1, 40 do
      lab.load(S0)
      lab.place(0, { x = 640, sword = false, facing = 1 }); lab.place(1, { x = 840, sword = true, facing = -1 }); C.q(lab, 8)
      local s1 = { { 1, 16, "left" }, { 2, 18, "attack" } }
      if aim == "D1" then s1[#s1 + 1] = { 16, 16, "down" } elseif aim == "D2" then s1[#s1 + 1] = { 15, 16, "down" } elseif aim == "D" then s1[#s1 + 1] = { 10, 16, "down" } end
      local s0 = { { 1, 120, "right" }, { k, 120, "down" }, { k, k, "jump" } }
      local got, dead
      lab.run(120, s0, s1, { log = false, each = function(t, lab)
        if lab.p(0).sword and not got then got = t .. C.sname(lab, 0):sub(1, 1) end
        if lab.p(0).dead and not dead then dead = t end
      end, stop = function() return got or dead end })
      out[#out + 1] = got and ("C" .. got) or (dead and "X" or ".")
    end
    lab.note(F("P1 throws %s from 200 px (press 2, release 17); P0 runs at it and slides at tick k=1..40: %s", aim, table.concat(out, " ")))
  end
end
