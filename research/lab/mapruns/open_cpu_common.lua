-- Opening kill against the built-in CPU (and idle for comparison): wider families.
return function(lab, sel)
  local C = lab.include("common")
  local function try(inp, cpu)
    C.start(lab, { cpu = cpu })
    local kill, died
    lab.run(120, inp, nil, { log = false, stop = function(t)
      if not kill and lab.p(1).state == 8 then kill = t end
      if not died and lab.p(0).state == 8 then died = t end
      return kill ~= nil or died ~= nil
    end })
    return kill, died
  end
  local fam = {}
  local AIM = { n = "", u = "+up", d = "+down" }
  -- throws: right from 1, attack held from k for 18; aim a added on the last m ticks of the wind-up (ticks k+15-m .. k+17)
  for _, a in ipairs({ "u", "d" }) do
    for m = 1, 6 do
      for k = 2, 26, 2 do
        fam[#fam + 1] = { ("throw%s%d k%d"):format(a, m, k), { { 1, 200, "right" }, { k, k + 17, "attack" }, { k + 15 - m, k + 17, AIM[a]:sub(2) } } }
      end
    end
  end
  -- fleche with a late height switch: hold right+h1, tap attack at k, from k+j hold right+h2
  for _, h1 in ipairs({ "n", "u", "d" }) do
    for _, h2 in ipairs({ "n", "u", "d" }) do
      if h1 ~= h2 then
        for k = 4, 20, 2 do
          for j = 2, 14, 2 do
            fam[#fam + 1] = { ("fsw%s%s k%d j%d"):format(h1, h2, k, j), { { 1, k + j - 1, "right" .. AIM[h1] }, { k, k, "attack" }, { k + j, 200, "right" .. AIM[h2] } } }
          end
        end
      end
    end
  end
  -- jump over: right+jump at 1 (and at k), attack (aim) at j
  for _, a in ipairs({ "n", "u", "d" }) do
    for k = 1, 9, 2 do
      for j = 10, 40, 3 do
        fam[#fam + 1] = { ("jover%s k%d j%d"):format(a, k, j), { { 1, 200, "right" .. AIM[a] }, { k, k, "jump" }, { k + j, k + j, "attack" } } }
      end
    end
  end
  -- back off then lunge (outside 64 px): left n ticks, then right+aim, fleche tap at k
  for _, a in ipairs({ "u", "d" }) do
    for n = 4, 16, 4 do
      for k = 6, 30, 3 do
        fam[#fam + 1] = { ("back%s n%d k%d"):format(a, n, k), { { 1, n, "left" }, { n + 1, 200, "right" .. AIM[a] }, { n + k, n + k, "attack" } } }
      end
    end
  end
  for _, cpu in ipairs({ true, false }) do
    local best, wins = {}, {}
    for _, f in ipairs(fam) do
      local kill, died = try(f[2], cpu)
      local fname = f[1]:match("^(%a+)")
      if kill and not died then
        wins[#wins + 1] = f[1]:gsub(" ", "") .. "=" .. kill
        if not best[fname] or kill < best[fname][1] then best[fname] = { kill, f[1] } end
      end
    end
    local bl = {}
    for k, v in pairs(best) do bl[#bl + 1] = ("%s:%d(%s)"):format(k, v[1], v[2]) end
    table.sort(bl)
    lab.note(("OPENX map %d opp %s n=%d wins=%d BEST %s"):format(sel, cpu and "CPU" or "idle", #fam, #wins, table.concat(bl, "  ")))
    for i = 1, #wins, 25 do lab.note(("WINS %s %s"):format(cpu and "CPU" or "idle", table.concat(wins, " ", i, math.min(#wins, i + 24)))) end
  end
end
