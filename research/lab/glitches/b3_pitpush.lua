-- b3: behind-rule respawn at a pit edge, then the leader pushes the fresh (invulnerable) spawn into the pit
return function(lab)
  local C = lab.include("common")
  local n = lab.note
  local PA, PB = 22, 26   -- pit columns (x 880..960)
  local function build(pa, pb)
    C.rbox(1, 0, 32, 2, 8, 20)
    for c = 0, 32 do C.rt(1, c, 9, 2) end
    C.rbox(1, pa, pb, 9, 11, 20)
  end
  local METHODS = {
    none = function(k) return nil end,
    walk = function(k) return function(t) if t >= k then return "left" end end end,
    stab = function(k) return function(t) if t == k then return "left" elseif t == k + 1 then return "left+attack" end end end,
    tapstab = function(k) return function(t) if t == k then return "left+attack" end end end,
    lowstab = function(k) return function(t) if t == k then return "left" elseif t == k + 1 then return "down+attack" elseif t > k + 1 and t < k + 20 then return "down" end end end,
    walkstab = function(k) return function(t) if t < k then return "left" elseif t == k then return "left+attack" end end end,
    slide = function(k) return function(t) if t < k then return "left" elseif t == k then return "left+down+jump" elseif t < k + 30 then return "down" end end end,
    jumpon = function(k) return function(t) if t == k then return "left+jump" elseif t > k and t < k + 40 then return "left" end end end,
  }
  local ORDER = { "none", "walk", "stab", "tapstab", "lowstab", "walkstab", "slide", "jumpon" }
  local function trial(L, seed, m, k, armed0, vin)
    lab.reset(); build(PA, PB)
    lab.place(0, { x = L, y = 143.85, facing = 1, sword = armed0 })
    lab.place(1, { x = 700, y = 143.85, facing = -1 })
    lab.run(2, nil, nil, { log = false })
    lab.kill(1)
    lab.run(119, nil, nil, { log = false })
    mod.game.set_rng_seed(seed)
    -- run until the victim is alive (appearance)
    lab.run(3, nil, nil, { log = false, stop = function(t, L2) return not L2.p(1).dead end })
    local sx = lab.p(1).x
    local ev = C.watch(lab, 90, METHODS[m](k), vin)
    local vd, ld
    for _, e in ipairs(ev) do if e.dead and e.i == 1 and not vd then vd = e end if e.dead and e.i == 0 and not ld then ld = e end end
    return sx, vd, ld
  end
  lab.section("spawn spots vs leader x")
  for L = 976, 1048, 8 do
    local cnt = {}
    for s = 1, 12 do local sx = trial(L, s * 104729, "none", 1, true) cnt[sx] = (cnt[sx] or 0) + 1 end
    local l = {} for k2, v in pairs(cnt) do l[#l + 1] = ("%.0f:%d"):format(k2, v) end
    n(("L=%d spots %s"):format(L, table.concat(l, " ")))
  end
  for _, armed in ipairs({ true, false }) do
    lab.section("push table armed=" .. tostring(armed))
    for L = 976, 1048, 8 do
      for _, m in ipairs(ORDER) do
        local cells = {}
        for _, k in ipairs({ 0, 2, 4, 6, 8, 10, 12, 14 }) do
          local kills, ldead, tot, tks = 0, 0, 0, {}
          for s = 1, 6 do
            local sx, vd, ld = trial(L, s * 104729, m, k, armed)
            tot = tot + 1
            if vd then kills = kills + 1; tks[#tks + 1] = ("%s%d"):format(vd.y > 150 and "p" or "s", vd.t) end
            if ld then ldead = ldead + 1 end
          end
          cells[#cells + 1] = ("k%d:%d/%d%s"):format(k, kills, tot, ldead > 0 and ("X" .. ldead) or "") .. (#tks > 0 and ("(" .. tks[1] .. ")") or "")
          if m == "none" then break end
        end
        n(("L=%d %-8s %s"):format(L, m, table.concat(cells, " ")))
      end
    end
  end
end
