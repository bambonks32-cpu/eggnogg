-- s09: choosing the spawn spot with the RNG seed (mod.game.set_rng_seed == poke 0x496DA0)
return function(lab)
  local E = lab.include("camp")(lab)
  local ENVN = lab.env and lab.env.name or "arena"
  local cache = {}
  -- state: victim v dead, 118 ticks elapsed (next-but-one tick is the appearance tick)
  local function base(v)
    if cache[v] then lab.load(cache[v]); return end
    lab.reset(); lab.kill(v); lab.run(118, nil, nil, { log = false })
    cache[v] = lab.save()
  end
  -- returns observed spot x, y, leader x after the tick, leader x before, which draw k matches (first), seed
  local function one(leader, L, seed, lin, opts)
    opts = opts or {}
    local v = 1 - leader
    base(v)
    lab.place(leader, { x = L, facing = leader == 0 and 1 or -1, vx = opts.vx or 0, y = opts.y })
    if opts.y then lab.place(leader, { x = L, y = opts.y, vx = opts.vx or 0, vy = opts.vy or 0 }) end
    lab.run(1, nil, nil, { log = false })
    local lbefore = lab.p(leader).x
    E.setseed(seed)
    local ins = { [leader] = lin }
    lab.run(1, ins[0], ins[1], { log = false })
    local pv, pl = lab.p(v), lab.p(leader)
    return pv, pl, lbefore
  end
  local function matchk(L, x, seed, g)
    local ks = {}
    for k = 1, 10 do if E.spot(L, seed, g, k) == x then ks[#ks + 1] = k end end
    return ks
  end
  local function sweep(tag, leader, L, n, lin, opts)
    local g = leader == 0 and 1 or -1
    local ok, okb, total, hist, miss = 0, 0, 0, {}, {}
    local ys = {}
    for i = 1, n do
      local seed = (i * 2246822519 + 3266489917) % 4294967296
      local pv, pl, lb = one(leader, L, seed, lin, opts)
      if not pv.dead then
        total = total + 1
        hist[pv.x] = (hist[pv.x] or 0) + 1
        local pa = E.spot(pl.x, seed, g)
        local pb = E.spot(lb, seed, g)
        if pa == pv.x then ok = ok + 1 end
        if pb == pv.x then okb = okb + 1 end
        if pa ~= pv.x and #miss < 4 then miss[#miss + 1] = ("seed%u obs%.0f predA%d predB%d Lafter%.2f Lbefore%.2f k=%s"):format(seed, pv.x, pa, pb, pl.x, lb, table.concat(matchk(pl.x, pv.x, seed, g), "/")) end
        local r4 = E.draw(seed, 4)
        local key = ("%.0f:%s"):format(pv.y, (r4 < 32768) and "lo" or "hi")
        ys[key] = (ys[key] or 0) + 1
      end
    end
    local hs = {}
    for x, c in pairs(hist) do hs[#hs + 1] = ("%d:%d"):format(x, c) end
    table.sort(hs)
    local yl = {}
    for k2, c in pairs(ys) do yl[#yl + 1] = k2 .. "=" .. c end
    table.sort(yl)
    lab.note(("%s [%s] leader P%d L=%s: n=%d match(leader x after tick)=%d match(before)=%d spots %s | y:r4 %s"):format(tag, ENVN, leader, tostring(L), total, ok, okb, table.concat(hs, " "), table.concat(yl, " ")))
    for _, m in ipairs(miss) do lab.note("   miss " .. m) end
  end

  lab.section("A P0 leader standing")
  for _, L in ipairs({ 752, 760, 756, 800, 832, 864 }) do sweep("A", 0, L, 200) end
  lab.section("B P1 leader standing")
  for _, L in ipairs({ 832, 824, 828, 800, 768 }) do sweep("B", 1, L, 200) end
  lab.section("D leader active on the appearance tick")
  sweep("D run", 0, 752, 100, "right", { vx = 2.5 })
  sweep("D jumppress", 0, 752, 100, "jump")
  sweep("D stabpress", 0, 752, 100, "attack")
  sweep("D air", 0, 752, 100, nil, { y = 100 })
  sweep("D P1 run", 1, 832, 100, "left", { vx = -2.5 })
  sweep("D P1 stab", 1, 832, 100, "attack")

  if ENVN == "arena" or ENVN == nil then
    lab.section("C real stab kill + seed set before every tick (mod style): which tick's seed decides")
    -- mod style: seed before tick t = H(t) except before tick T where it is the chosen one
    local function H(t) return (t * 1103515245 + 4242) % 4294967296 end
    for _, leader in ipairs({ 0, 1 }) do
      local v = 1 - leader
      for _, off in ipairs({ 124, 125, 126, 127 }) do
        local agree, n = 0, 0
        local detail = {}
        for trial = 1, 12 do
          lab.reset()
          local dir = leader == 0 and 1 or -1
          lab.place(leader, { x = 792 - dir * 20, facing = dir, sword = true })
          lab.place(v, { x = 792 + dir * 6, facing = -dir, sword = false })
          lab.run(4, nil, nil, { log = false })
          local D, R, chosen, T
          chosen = (trial * 2654435761 + 11) % 4294967296
          local ins = { [leader] = { { 1, 1, "attack" } } }
          lab.run(300, ins[0], ins[1], { log = false, each = function(t)
            local pv = lab.p(v)
            if not D and pv.dead then D = t; T = D + off end
            if D and not R and not pv.dead then R = t end
            -- set the seed for the NEXT tick (t+1)
            if T and t + 1 == T then E.setseed(chosen) else E.setseed(H(t + 1)) end
          end, stop = function() return R ~= nil end })
          if R then
            n = n + 1
            local pv, pl = lab.p(v), lab.p(leader)
            local pred = E.spot(pl.x, chosen, dir)
            if pred == pv.x then agree = agree + 1 end
            if trial <= 3 then detail[#detail + 1] = ("D=%d R=%d R-D=%d L=%.2f obs=%.0f pred=%d"):format(D, R, R - D, pl.x, pv.x, pred) end
          end
        end
        lab.note(("C leader P%d: chosen seed set before tick D+%d -> prediction matches %d/%d   %s"):format(leader, off, agree, n, table.concat(detail, " ; ")))
      end
    end

    lab.section("G example seeds per outcome")
    for _, L in ipairs({ 752, 760 }) do
      for _, off in ipairs({ 64, 72, 80, 88, 96 }) do
        local x = L + off
        local list = E.seeds_for(L, x, 3, 1)
        if #list > 0 then
          local obs = {}
          for _, s in ipairs(list) do local pv = one(0, L, s); obs[#obs + 1] = ("%u->%.0f(r4 %s)"):format(s, pv.x, E.draw(s, 4) < 32768 and "lo" or "hi") end
          lab.note(("G P0 L=%d offset +%d (x=%d): %s"):format(L, off, x, table.concat(obs, " ")))
        end
      end
    end
  end
end
