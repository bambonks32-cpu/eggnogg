-- Opening-kill sweep: many families of first inputs; kill tick of P1 (first tick dead), P0 alive.
return function(lab, sel)
  local C = lab.include("common")
  local results = {}
  local function try(name, inp, cpu, maxT)
    C.start(lab, { cpu = cpu })
    local kill, died
    lab.run(maxT or 90, inp, nil, { log = false, stop = function(t)
      if not kill and lab.p(1).state == 8 then kill = t end
      if not died and lab.p(0).state == 8 then died = t end
      return kill ~= nil or died ~= nil
    end })
    return kill, died
  end
  local fam = {}
  local aims = { [""] = "", u = "+up", d = "+down" }
  for _, a in ipairs({ "", "u", "d" }) do
    for k = 1, 24 do  -- fleche: hold right(+aim) from 1, tap attack at k
      fam[#fam + 1] = { ("fleche%s k%d"):format(a, k), { { 1, 200, "right" .. aims[a] }, { k, k, "attack" } } }
    end
    for k = 1, 24 do  -- throw: right(+aim) from 1, attack held k..k+17
      fam[#fam + 1] = { ("throw%s k%d"):format(a, k), { { 1, 200, "right" .. aims[a] }, { k, k + 17, "attack" } } }
    end
    for k = 2, 30 do  -- glide stab: right 1..k-1, then attack(+aim) at k with no direction
      fam[#fam + 1] = { ("glide%s k%d"):format(a, k), { { 1, k - 1, "right" }, { k, k, "attack" .. aims[a] }, { k + 1, 200, aims[a] ~= "" and aims[a]:sub(2) or nil } } }
    end
    for k = 1, 30 do  -- jump at 1 holding right(+aim), attack tap at k
      fam[#fam + 1] = { ("jumpatk%s k%d"):format(a, k), { { 1, 200, "right" .. aims[a] }, { 1, 1, "jump" }, { k, k, "attack" } } }
    end
    for k = 1, 30 do  -- walk/run then standing stab: right 1..k, then attack(+aim) at k+1 with direction released
      fam[#fam + 1] = { ("stand%s k%d"):format(a, k), { { 1, k, "right" }, { k + 2, k + 2, "attack" .. aims[a] }, { k + 2, 200, aims[a] ~= "" and aims[a]:sub(2) or nil } } }
    end
  end
  for _, cpu in ipairs({ false, true }) do
    local best = {}
    local line = {}
    for _, f in ipairs(fam) do
      local kill, died = try(f[1], f[2], cpu)
      local fname = f[1]:match("^(%S+)")
      if kill and not died then
        if not best[fname] or kill < best[fname][1] then best[fname] = { kill, f[1] } end
      end
      line[#line + 1] = ("%s=%s%s"):format(f[1]:gsub(" ", ""), kill and tostring(kill) or "-", died and ("D" .. died) or "")
    end
    local bl = {}
    for k, v in pairs(best) do bl[#bl + 1] = ("%s:%d(%s)"):format(k, v[1], v[2]) end
    table.sort(bl)
    lab.note(("OPEN map %d opp %s BEST %s"):format(sel, cpu and "CPU" or "idle", table.concat(bl, "  ")))
    for i = 1, #line, 30 do lab.note(("ALL %s %s"):format(cpu and "CPU" or "idle", table.concat(line, " ", i, math.min(#line, i + 29)))) end
  end
end
