-- Session 2: medal ticks for the drill designs (geo_wall map: wall face 1472, open floor at x < 1440)
return function(lab)
  local C = lab.include("c2"); C.init(lab)
  -- 1 corner kick-kick: second press at h+k, victim holds up after the hit
  local cells = {}
  for k = 6, 26 do
    lab.reset(); C.put(1, 1467, -1, false); C.put(0, 1439, 1, false)
    lab.run(22, "up", nil, { log = false })
    local h, hits, prev = nil, {}, C.hp(1)
    lab.run(80, function(t) if t == 1 then return "up+attack" end if h and t == h + k then return "up+right+attack" end if h and t >= h + k - 6 and t < h + k then return "up+right" end return "up" end,
      function(t) if h and t > h then return "up" end end, { log = false, each = function(t) local x = C.hp(1); if x < prev then hits[#hits + 1] = t; h = h or t end; prev = x end })
    cells[#cells + 1] = ("k%d:%s"):format(k, hits[2] and tostring(hits[2]) or ".")
  end
  lab.note("M1 corner kick-kick (2nd hit tick by press h+k): " .. table.concat(cells, " "))
  -- 2 block punish: dummy stabs mid at t1 from gap 20/36; player low stab at contact+k
  for _, gap in ipairs({ 20, 26, 36 }) do
    cells = {}
    for k = 8, 30 do
      lab.reset(); C.put(0, 1300, 1, true); C.put(1, 1300 + gap, -1, true)
      lab.run(22, nil, nil, { log = false })
      local contact, dead
      lab.run(80, { { 1, 1, "attack" } }, function(t)
        if not contact and C.recoil(1) < 0 then contact = t end
        if contact then if t == contact + k then return "down+attack" end if t >= contact + 4 then return "down" end end
      end, { log = false, each = function(t) if lab.p(0).dead then dead = dead or t end end })
      cells[#cells + 1] = ("k%d:%s"):format(k, dead and tostring(dead) or ".")
    end
    lab.note(("M2 block punish gap %d (death tick by press contact+k): %s"):format(gap, table.concat(cells, " ")))
  end
  -- 3 leap skewer: dummy stabs high (or low) at t5 from gap g; player jumps toward at t
  for _, sa in ipairs({ "up", "down" }) do
    for _, gap in ipairs({ 16, 20, 22, 24, 26 }) do
      cells = {}
      for j = 1, 16 do
        lab.reset(); C.put(0, 1300, 1, true); C.put(1, 1300 + gap, -1, true)
        lab.run(22, sa, nil, { log = false })
        local dead, vd
        lab.run(60, function(t) return t == 5 and (sa .. "+attack") or sa end, function(t) if t == j then return "jump+left" end if t > j then return "left" end end,
          { log = false, each = function(t) if lab.p(0).dead then dead = dead or t end; if lab.p(1).dead then vd = vd or t end end })
        cells[#cells + 1] = ("j%d:%s"):format(j, (dead and vd) and "X" or (dead and tostring(dead) or (vd and "v" or ".")))
      end
      lab.note(("M3 leap skewer vs stab %s at t5 gap %d (stabber death tick by jump tick): %s"):format(sa, gap, table.concat(cells, " ")))
    end
  end
  -- 4 bind offbalance then kill: p0 left at 1300, high stab into a low guard at gap 16 (t1), then low/mid stab at t
  for _, fin in ipairs({ "down", "mid" }) do
    cells = {}
    for t2 = 20, 40, 2 do
      lab.reset(); C.put(0, 1300, 1, true); C.put(1, 1316, -1, true)
      lab.run(22, "up", "down", { log = false })
      local dead
      lab.run(90, function(t) if t == 1 then return "up+attack" end if t == t2 then return fin == "mid" and "attack" or "down+attack" end if t > 8 then return fin == "mid" and nil or "down" end return "up" end,
        "down", { log = false, each = function(t) if lab.p(1).dead then dead = dead or t end end })
      cells[#cells + 1] = ("%d:%s"):format(t2, dead and tostring(dead) or ".")
    end
    lab.note(("M4 bind offbalance then %s stab at t (death tick): %s"):format(fin, table.concat(cells, " ")))
  end
  -- 5 step-down stab ticks (attacker on a 1-tile step 8 px from the edge) are measured in e02@up1; air kick chain in d06.
end
