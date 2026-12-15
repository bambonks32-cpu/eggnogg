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

  lab.section("G throw at r=k0, then jump (hold h) or slide at r=j when the respawn is ahead")
  for _, vb in ipairs(VO) do
    for _, k0 in ipairs({ 0, 9 }) do
      for _, mode in ipairs({ "jump1", "jump14", "slide" }) do
        local cells, bestx = {}, nil
        for j = 170, 214, 2 do
          local plan = function(r)
            if r >= k0 and r < k0 + 18 then return "right+attack" end
            if mode == "jump1" and r == j then return "right+jump" end
            if mode == "jump14" and r >= j and r < j + 14 then return "right+jump" end
            if mode == "slide" and r >= j and r < j + 24 then return "right+down" end
            return "right"
          end
          local o = go(plan, vb, 520)
          if o.cross2 and not o.ldead and (not bestx or o.cross2 < bestx) then bestx = o.cross2 end
          cells[#cells + 1] = ("%d:%s"):format(j, fmt(o))
        end
        lab.note(("G vs %s k0=%d %s best safe cross=%s :: %s"):format(vb, k0, mode, tostring(bestx), table.concat(cells, " ")))
      end
    end
  end
  lab.section("H no kill: jump/slide over the entry spawn at r=j")
  for _, vb in ipairs(VO) do
    for _, mode in ipairs({ "jump1", "jump14", "slide" }) do
      local cells, bestx = {}, nil
      for j = 40, 90, 2 do
        local plan = function(r)
          if mode == "jump1" and r == j then return "right+jump" end
          if mode == "jump14" and r >= j and r < j + 14 then return "right+jump" end
          if mode == "slide" and r >= j and r < j + 24 then return "right+down" end
          return "right"
        end
        local o = go(plan, vb, 520)
        if o.cross2 and not o.ldead and (not bestx or o.cross2 < bestx) then bestx = o.cross2 end
        cells[#cells + 1] = ("%d:%s"):format(j, fmt(o))
      end
      lab.note(("H vs %s %s best safe cross=%s :: %s"):format(vb, mode, tostring(bestx), table.concat(cells, " ")))
    end
  end
  lab.section("I baseline: P1 removed far away (no opponent in the room): plain run time")
  do
    lab.load(B)
    local cross, cross2
    lab.run(520, "right", nil, { log = false, each = function(t)
      if not cross and lab.active_room() ~= R then cross = t end
      if cross and lab.p(1).y > -50 then lab.place(1, { x = RL + 40, y = -60 }) end
      if cross and not cross2 and lab.active_room() ~= R + 1 then cross2 = t - cross end
    end, stop = function() return cross2 ~= nil end })
    lab.note(("I empty-room crossing: %s ticks"):format(tostring(cross2)))
  end
end
