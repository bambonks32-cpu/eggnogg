-- a18: crossing aerials with other systems. On maps/blank24: (W) a flying sword meets a jumper (nothing / air fleche / air kick),
-- (J) jumping over a thrown sword, (C) kick-disarm-catch check, (I) invulnerable target. On maps/hzmine: (T) air throw lights the mine.
-- On the default arena: (B) aerials at the room border as leader / non-leader.
return function(lab)
  local G, C, A = lab.include("common3").setup(lab)
  local fl = lab.floor_y(792, 0)
  local mode = (fl and fl > 300) and "blank" or ((G.gettile(680, 152) == 6) and "mine" or "arena")
  lab.note("mode " .. mode)
  local FY = (mode == "blank") and 351.85 or 143.85
  local function swords() local r = {}; for _, th in ipairs(lab.things()) do if th.type == 2 then r[#r + 1] = th end end; return r end
  if mode == "blank" then
    ---------------------------------------------------------------- W flying sword vs jumper
    lab.section("W sword vs jumper")
    for _, act in ipairs({ "none", "fleche", "kick", "none-una" }) do
      local armed = act == "none" or act == "fleche"
      lab.table(("W %s: p0 jumps t1 at x700; sword spawned t1 at x700+4*a (vx -4, owner p1) at height h above the floor (rows h, cols a / attack k)"):format(act),
        { 2, 8, 14, 20, 26, 32, 38 }, { "10/3", "10/9", "16/3", "16/9", "16/15", "22/9", "22/15", "28/15", "28/21" }, function(h, ak)
        local a, k = ak:match("(%d+)/(%d+)"); a, k = tonumber(a), tonumber(k)
        lab.reset()
        lab.place(1, { x = 1000, facing = -1, sword = false })
        lab.place(0, { x = 700, facing = 1, sword = armed })
        G.run(10)
        local s = lab.spawn_sword(700 + 4 * a, FY - h, -4, 0, 1)
        local res, dead0
        local wasarmed = C.armed(0)
        G.run(60, function(t)
          local x = t == 1 and "jump" or ""
          if (act == "fleche" or act == "kick") and t == k then x = G.join(x, "attack") end
          return x
        end, nil, { each = function(t)
          if not dead0 and C.dead(0) then dead0 = t end
          if not res then
            if not wasarmed and C.armed(0) then res = "C" .. t end
            for _, th in ipairs(swords()) do if th.vx > 0.5 then res = "D" .. t end end
          end
        end })
        return (dead0 and ("X" .. dead0) or "") .. (res or (dead0 and "" or "."))
      end, { corner = "h" })
    end
    ---------------------------------------------------------------- J jump over a thrown sword
    lab.section("J jump over throws")
    for _, aim in ipairs({ "", "up", "down" }) do
      for _, D in ipairs({ 48, 80, 112, 144, 176 }) do
        for _, p0armed in ipairs({ false, true }) do
          -- dry run: release tick of p1's throw (p1 runs left 4 ticks, then holds attack 20)
          local function setup()
            lab.reset()
            lab.place(0, { x = 700, facing = 1, sword = p0armed })
            lab.place(1, { x = 700 + D, facing = -1, sword = true })
            G.run(10)
          end
          local function p1in(t)
            local x = "left"
            if aim ~= "" and t >= 5 then x = G.join(x, aim) end
            if t >= 5 and t < 25 then x = G.join(x, "attack") end
            return x
          end
          setup()
          local rel
          G.run(60, nil, p1in, { each = function(t) if not rel and not C.armed(1) then rel = t end end })
          local s = {}
          local ok = {}
          for j = -12, 30 do
            setup()
            local dead0, caught
            G.run(120, function(t) return t == rel + j and "jump" or "" end, p1in, { each = function(t)
              if not dead0 and C.dead(0) then dead0 = t end
              if not p0armed and C.armed(0) and not caught then caught = t end
            end })
            local c = dead0 and "x" or (caught and "c" or "o")
            s[#s + 1] = c
            if c ~= "x" then ok[#ok + 1] = j end
          end
          lab.note(("J aim=%s D=%d p0armed=%s release t%s: jump at release-12..+30: %s"):format(aim == "" and "mid" or aim, D, tostring(p0armed), tostring(rel), table.concat(s)))
        end
      end
    end
    ---------------------------------------------------------------- C kick-disarm-catch
    lab.section("C kick catch")
    for _, q in ipairs({ 9, 12, 15 }) do
      lab.reset()
      lab.place(0, { x = 760, facing = 1, sword = false })
      lab.place(1, { x = 800, facing = -1, sword = true })
      G.run(20)
      local log = {}
      local J, armT, dT = 1, nil, nil
      G.run(160, function(t)
        local p = lab.p(0)
        if t == J then return "jump+right" end
        if t == J + 14 and J == 1 then return "attack+right" end
        if J > 1 and t == J + q then return "attack+right" end
        if t > J + 3 and p.grounded then J = t + 1; return "jump+right" end
        return "right"
      end, nil, { each = function(t)
        if not armT and C.armed(0) then armT = t; log[#log + 1] = ("p0 armed at t%d x%.1f y%.1f air=%s"):format(t, lab.p(0).x, lab.p(0).y, tostring(not lab.p(0).grounded)) end
        if not dT and C.dead(1) then dT = t; log[#log + 1] = ("p1 dead t%d (p0 %s)"):format(t, C.st(0)) end
      end, stop = function() return dT end })
      lab.note(("C q=%d: %s"):format(q, table.concat(log, "; ")))
    end
    ---------------------------------------------------------------- I invulnerable / stunned target
    lab.section("I target state")
    for _, tgt in ipairs({ "inv15", "stun" }) do
      for _, atk in ipairs({ "none", "fleche", "kick" }) do
        local res = {}
        for _, gap in ipairs({ 32, 40, 44, 50, 56 }) do
          for _, k in ipairs({ 9, 15, 21, 27 }) do
            lab.reset()
            lab.place(0, { x = 760, facing = 1, sword = atk ~= "kick" })
            lab.place(1, { x = 760 + gap, facing = -1, sword = false })
            G.run(20)
            if tgt == "inv15" then lab.poke(1, 0x7C, "u8", 40) end
            local c = G.trial(90, function(t)
              local x = t == 1 and "jump" or ""
              if t <= 36 then x = G.join(x, "right") end
              if atk ~= "none" and t == k then x = G.join(x, "attack") end
              if tgt == "stun" and t == 2 then end
              return x
            end, function(t) return "" end, { each = function(t)
              if tgt == "inv15" then if lab.peek(1, 0x7C, "u8") < 5 then lab.poke(1, 0x7C, "u8", 40) end end
            end })
            res[#res + 1] = ("%d/%d:%s"):format(gap, k, c)
          end
        end
        lab.note(("I target=%s atk=%s: %s"):format(tgt, atk, table.concat(res, " ")))
      end
    end
  elseif mode == "mine" then
    ---------------------------------------------------------------- T air throw lights the mine
    lab.section("T air throw mine")
    for _, aim in ipairs({ "", "down", "up" }) do
      local cells = {}
      for D = 24, 200, 16 do
        local row = {}
        for k = 1, 21, 4 do
          lab.reset()
          lab.place(1, { x = 1040, facing = -1, sword = false })
          lab.place(0, { x = 688 + D, facing = -1, sword = true })
          G.run(10)
          local lit
          G.run(200, function(t)
            local x = t == 1 and "jump" or ""
            if aim ~= "" and t >= 2 then x = G.join(x, aim) end
            if t >= k and t < k + 16 then x = G.join(x, "attack") end
            return x
          end, nil, { each = function(t) for _, th in ipairs(lab.things()) do if th.type == 4 then lit = lit or t end end end })
          row[#row + 1] = lit and ("L" .. lit) or (C.dead(0) and "X" or ".")
        end
        cells[#cells + 1] = ("D%d:%s"):format(D, table.concat(row, ","))
      end
      lab.note(("T aim=%s (jump, hold attack 16 from k=1,5,..21; D = distance from the mine's right edge): %s"):format(aim == "" and "none" or aim, table.concat(cells, " ")))
    end
  else
    ---------------------------------------------------------------- B border
    lab.section("B border")
    local P0, P1 = lab.ptr(0), lab.ptr(1)
    for _, lead in ipairs({ "p0", "p1", "none" }) do
      for _, e in ipairs({ 0, 4, 8, 16, 24 }) do
        local res = {}
        for _, gk in ipairs({ { 40, 13 }, { 40, 17 }, { 48, 21 }, { 56, 25 } }) do
          lab.reset()
          local vx = 1048 - e
          lab.place(1, { x = vx, facing = -1, sword = false })
          lab.place(0, { x = vx - gk[1], facing = 1, sword = false })
          G.run(10)
          local lp = lead == "p0" and P0 or (lead == "p1" and P1 or 0)
          local hits = {}
          local hp = 100
          local c = G.trial(120, function(t)
            lab.poke(0x541E0C, 0, "u32", lp)
            local x = t == 1 and "jump" or ""
            if t <= 36 then x = G.join(x, "right") end
            if t == gk[2] then x = G.join(x, "attack") end
            return x
          end, nil, { each = function(t) if C.hp(1) < hp then hits[#hits + 1] = ("-%d@%d"):format(hp - C.hp(1), t); hp = C.hp(1) end end })
          res[#res + 1] = ("%d/%d:%s[%s x1=%.0f room=%d]"):format(gk[1], gk[2], c, table.concat(hits, ","), lab.p(1).x, lab.p(1).room)
        end
        lab.note(("B leader=%s victim %d px from the right border x1048: %s"):format(lead, e, table.concat(res, " ")))
      end
    end
  end
end
