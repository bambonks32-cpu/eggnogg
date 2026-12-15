-- s07b: room entry deeper + running through a room (MAP=maps/rooms: 5 flat rooms, centre room 2 = x 1056..1584)
return function(lab)
  local E = lab.include("camp")(lab)
  local R = lab.active_room()
  local RL, RR = R * 528, R * 528 + 528
  local function inv(i) return E.inv(i) end
  local function tw(me, o) return o.x > me.x and "right" or "left" end
  local VB = {
    none = function() return nil end,
    waitstab = function(r, me, o) if math.abs(o.x - me.x) <= 42 and r % 5 == 0 then return "up+attack" end return "up" end,
    bufatk = function(r) if r >= 5 and r <= 6 then return "attack" end end,          -- buffered attack during the freeze
    upguard = function() return "up" end,
    runat = function(r, me, o) return tw(me, o) end,
  }
  local VO = { "none", "upguard", "waitstab", "bufatk", "runat" }
  -- base: P1 dead (lab.kill), P0 placed 30 px before the right edge running
  lab.reset(); lab.kill(1); lab.run(20, nil, nil, { log = false })
  lab.place(0, { x = RR - 30, facing = 1, vx = 2.5 })
  local B = lab.save()
  -- run a leader plan from B; r counts from the crossing tick (r=0)
  local function go(plan, vb, maxt)
    lab.load(B)
    local cross, kill, ldead, cross2, info = nil, nil, nil, nil, {}
    lab.run(maxt or 420, function(t, lab)
      local r = cross and (t - cross) or -1
      return plan(r, lab.p(0), lab.p(1))
    end, function(t, lab)
      if not cross then return nil end
      return VB[vb](t - cross, lab.p(1), lab.p(0))
    end, { log = false, each = function(t)
      if not cross and lab.active_room() ~= R then cross = t end
      if cross then
        local r = t - cross
        if not kill and lab.p(1).dead then kill = r end
        if not ldead and lab.p(0).dead then ldead = r end
        if kill and not info.back and not lab.p(1).dead then info.back = r; info.bx = lab.p(1).x - lab.p(0).x end
        if not cross2 and lab.active_room() ~= R + 1 then cross2 = r end
      end
    end, stop = function() return cross2 ~= nil or ldead ~= nil end })
    return { kill = kill, ldead = ldead, cross2 = cross2, back = info.back, bx = info.bx }
  end
  local function fmt(o) return ("k%s/L%s/x%s%s"):format(tostring(o.kill or "-"), tostring(o.ldead or "-"), tostring(o.cross2 or "-"), o.back and ("/back+" .. o.back .. "@" .. ("%.0f"):format(o.bx)) or "") end

  lab.section("A plain run (hold right): reach next edge?")
  for _, vb in ipairs(VO) do lab.note(("A run vs %s: %s"):format(vb, fmt(go(function() return "right" end, vb)))) end

  lab.section("B fleche in stride: hold right(+aim), tap attack at r=k, keep running")
  for _, aim in ipairs({ "", "up", "down" }) do
    for _, vb in ipairs(VO) do
      local cells = {}
      for k = 20, 80, 3 do
        local a = aim ~= "" and ("+" .. aim) or ""
        cells[#cells + 1] = ("%d:%s"):format(k, fmt(go(function(r) if r == k then return "right+attack" .. a end return "right" .. a end, vb)))
      end
      lab.note(("B aim=%s vs %s: %s"):format(aim == "" and "mid" or aim, vb, table.concat(cells, " ")))
    end
  end
  lab.section("C throw in stride: hold right, hold attack from r=k for 18 ticks")
  for _, vb in ipairs(VO) do
    local cells = {}
    for k = 0, 50, 3 do
      cells[#cells + 1] = ("%d:%s"):format(k, fmt(go(function(r) if r >= k and r < k + 18 then return "right+attack" end return "right" end, vb)))
    end
    lab.note(("C vs %s: %s"):format(vb, table.concat(cells, " ")))
  end
  lab.section("D jump over: hold right, jump at r=k (held 1..14 ticks)")
  for _, hold in ipairs({ 1, 14 }) do
    for _, vb in ipairs(VO) do
      local cells = {}
      for k = 30, 75, 3 do
        cells[#cells + 1] = ("%d:%s"):format(k, fmt(go(function(r) if r >= k and r < k + hold then return "right+jump" end return "right" end, vb)))
      end
      lab.note(("D hold=%d vs %s: %s"):format(hold, vb, table.concat(cells, " ")))
    end
  end
  lab.section("E stop and stab at inv end: run to gap G, stop, stab up at r=k")
  for _, vb in ipairs(VO) do
    local cells = {}
    for _, k in ipairs({ 40, 42, 44, 46, 48, 52 }) do
      for _, G in ipairs({ 34, 40 }) do
        local plan = function(r, me, o)
          if o.dead then return "right" end
          local gap = o.x - me.x
          if r >= k then if r == k then return "attack+up" end if r > k + 22 then return "right" end return "up" end
          if gap > G then return "right+up" end
          return "up"
        end
        cells[#cells + 1] = ("k%d,G%d:%s"):format(k, G, fmt(go(plan, vb)))
      end
    end
    lab.note(("E vs %s: %s"):format(vb, table.concat(cells, " ")))
  end
  lab.section("F earliest kill: P0 teleported to gap G at the crossing+1, stab up at r=k")
  for _, G in ipairs({ 30, 36, 40 }) do
    local cells = {}
    for k = 30, 46, 1 do
      lab.load(B)
      local cross, kill, ld
      lab.run(200, function(t) if cross and t - cross == k then return "attack+up" end if cross then return "up" end return "right" end, nil, { log = false, each = function(t)
        if not cross and lab.active_room() ~= R then cross = t; lab.place(0, { x = lab.p(1).x - G, facing = 1 }) end
        if cross and not kill and lab.p(1).dead then kill = t - cross end
        if cross and not ld and lab.p(0).dead then ld = t - cross end
      end, stop = function(t) return kill or ld or (cross and t > cross + 90) end })
      cells[#cells + 1] = ("%d:%s%s"):format(k, tostring(kill or "-"), ld and ("X" .. ld) or "")
    end
    lab.note(("F G=%d stab at r=k -> kill r: %s"):format(G, table.concat(cells, " ")))
  end
end
