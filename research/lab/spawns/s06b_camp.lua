-- s06b: camping tables, armed camper (P0) vs armed victim (P1).
-- Codes per victim behaviour: K killed (all spots), k killed at some spots, X camper died (all), x camper died at some, T mixed, . nothing
return function(lab)
  local E = lab.include("camp")(lab)
  local VO = E.VORDER
  local VSW = os.getenv and os.getenv("VSW") -- unused
  local function aimS(a) return a ~= "" and ("+" .. a) or "" end
  local function header() return "cols: " .. table.concat(VO, " ") end

  -- seed check for AHEAD spots
  lab.section("S seed forcing check (L=752, spots 824/840)")
  local SA = { [824] = E.seeds_for(752, 824, 3), [840] = E.seeds_for(752, 840, 3) }
  local bad = 0
  for x, list in pairs(SA) do
    for _, s in ipairs(list) do
      local r = E.trial({ lx = 752, seed = s, cpol = function() return nil end, maxr = 2 })
      lab.note(("S seed %u predicted %d observed %s"):format(s, x, tostring(r.spot)))
      if r.spot ~= x then bad = bad + 1 end
    end
  end
  lab.note("S mismatches: " .. bad)

  local function run_family(name, setup, seeds, mkpol, aims, ks, vsword, csword)
    if vsword == false then name = name .. "/vU" end
    if csword == false then name = name .. "/cU" end
    lab.section(("F %s (%s) %s"):format(name, setup.tag, header()))
    local best = {}
    local topk = {}
    for _, aim in ipairs(aims) do
      for _, k in ipairs(ks) do
        local cells, ktimes = {}, {}
        for _, vb in ipairs(VO) do
          local list = {}
          for _, s in ipairs(seeds) do
            local r = E.trial({ lx = setup.lx, cface = setup.cface, seed = s, vsword = vsword, csword = csword,
              cpol = mkpol(aim, k), vpol = E.V[vb], maxr = 60 })
            list[#list + 1] = r
          end
          local c = E.code(list)
          cells[#cells + 1] = c
          if c == "K" then
            best[vb] = best[vb] or {}
            local key = (aim == "" and "mid" or aim)
            best[vb][key] = best[vb][key] or {}
            table.insert(best[vb][key], k)
          end
          if vb == "none" then
            for _, r in ipairs(list) do ktimes[#ktimes + 1] = r.kill and tostring(r.kill) or (r.cdead and ("X" .. r.cdead) or "-") end
          end
        end
        local nk, nx = 0, 0
        for _, c in ipairs(cells) do if c == "K" then nk = nk + 1 end; if c == "X" or c == "x" or c == "T" then nx = nx + 1 end end
        topk[#topk + 1] = { nk = nk, nx = nx, aim = aim == "" and "mid" or aim, k = k }
        lab.note(("F %s aim=%s k=%2d: %s  | killed %d/%d, camper hurt %d | none-kill-r: %s"):format(name, aim == "" and "mid" or aim, k, table.concat(cells, " "), nk, #VO, nx, table.concat(ktimes, ",")))
      end
    end
    table.sort(topk, function(a, b) if a.nk ~= b.nk then return a.nk > b.nk end return a.nx < b.nx end)
    local tp = {}
    for i = 1, math.min(5, #topk) do tp[#tp + 1] = ("%s k%d=%d(hurt%d)"):format(topk[i].aim, topk[i].k, topk[i].nk, topk[i].nx) end
    lab.note(("BEST %s: %s"):format(name, table.concat(tp, "; ")))
    for _, vb in ipairs(VO) do
      local parts = {}
      for _, a in ipairs({ "mid", "up", "down" }) do
        if best[vb] and best[vb][a] then parts[#parts + 1] = a .. ":" .. table.concat(best[vb][a], ",") end
      end
      lab.note(("W %s vs %s: %s"):format(name, vb, #parts > 0 and table.concat(parts, " ") or "NONE"))
    end
  end

  local AHEAD = { tag = "P0 at 752 facing right, spawn 824/840", lx = 752, cface = 1 }
  local BEHIND = { tag = "P0 at 992 facing right, spawn 952 behind", lx = 992, cface = 1 }
  local BEHINDF = { tag = "P0 at 992 facing LEFT, spawn 952", lx = 992, cface = -1 }
  local seedsA = { SA[824][1], SA[840][1] }
  local seedsB = { 12345 }
  local AIMS = { "", "up", "down" }

  local function fleche(aim, k) return function(r) local s = "right" .. aimS(aim); if r == k then s = s .. "+attack" end; return s end end
  local function throw(aim, a) return function(r) local s = "right" .. aimS(aim); if r >= a and r <= a + 18 then s = s .. "+attack" end; return s end end
  local function stopstab(aim, k) return function(r)
    if r < k then return "right" .. aimS(aim) end
    if r == k then return "attack" .. aimS(aim) end
    return aim ~= "" and aim or nil end end
  local function bstab(aim, k) return function(r)
    if r == k then return "left+attack" .. aimS(aim) end
    return aim ~= "" and aim or nil end end
  local function bwalk(aim, k) return function(r)
    if r == k then return "left+attack" .. aimS(aim) end
    return "left" .. aimS(aim) end end
  local function bpre(aim, k) return function(r)
    if r == k then return "attack" .. aimS(aim) end
    return aim ~= "" and aim or nil end end

  local function jstab(aim, k) return function(r)
    if r == 0 then return "right+jump" end
    if r == k then return "right+attack" .. aimS(aim) end
    return "right" .. aimS(aim) end end
  local function bjump(aim, k) return function(r)
    if r == 0 then return "left+jump" end
    if r == k then return "left+attack" .. aimS(aim) end
    return "left" .. aimS(aim) end end
  local function kick(aim, k) return function(r)
    if r == k then return "right+attack" .. aimS(aim) end
    if r < k then return "right" .. aimS(aim) end
    return aim ~= "" and aim or nil end end
  local function hopkick(aim, k) return function(r)
    if r == k then return "down+right+jump+attack" end
    if r < k then return "right" end
    return nil end end
  local function bunarm(aim, k) return function(r)
    if r == k then return "left+attack" .. aimS(aim) end
    return aim ~= "" and aim or nil end end
  local FAM = os.getenv and os.getenv("FAM") or "all"
  local function want(n) return FAM == "all" or FAM:find(n, 1, true) end
  if want("A") then
    run_family("bpre", BEHINDF, seedsB, bpre, AIMS, lab.range(0, 24, 1))
    run_family("bwalk", BEHIND, seedsB, bwalk, AIMS, lab.range(0, 24, 2))
    run_family("bjump", BEHIND, seedsB, bjump, AIMS, lab.range(2, 30, 2))
    run_family("fleche", AHEAD, seedsA, fleche, AIMS, lab.range(0, 30, 1))
    run_family("stopstab", AHEAD, seedsA, stopstab, AIMS, lab.range(4, 30, 2))
    run_family("throw", AHEAD, seedsA, throw, AIMS, lab.range(0, 20, 2))
    run_family("jstab", AHEAD, seedsA, jstab, AIMS, lab.range(4, 40, 2))
  end
  if want("U") then
    run_family("bpre", BEHINDF, seedsB, bpre, AIMS, lab.range(0, 24, 2), false)
    run_family("fleche", AHEAD, seedsA, fleche, AIMS, lab.range(0, 30, 2), false)
    run_family("throw", AHEAD, seedsA, throw, { "" }, lab.range(0, 20, 2), false)
    run_family("bunarm", BEHIND, seedsB, bwalk, AIMS, lab.range(0, 30, 2), nil, false)
    run_family("bunarm", BEHIND, seedsB, bwalk, AIMS, lab.range(0, 30, 2), false, false)
    run_family("kick", AHEAD, seedsA, kick, AIMS, lab.range(4, 40, 2), nil, false)
    run_family("kick", AHEAD, seedsA, kick, AIMS, lab.range(4, 40, 2), false, false)
    run_family("hopkick", AHEAD, seedsA, hopkick, { "" }, lab.range(4, 40, 2), nil, false)
    run_family("hopkick", AHEAD, seedsA, hopkick, { "" }, lab.range(4, 40, 2), false, false)
  end
end
