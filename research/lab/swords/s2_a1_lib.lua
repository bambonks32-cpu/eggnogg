-- Block A: openers by distance. p0 attacks (left, facing right), p1 defender behaviour. Fastest kill per option family.
local C
local HS = { "", "up", "down" }
local HN = { [""] = "M", up = "H", down = "L" }
local DEF = {
  H = { pre = "up", inp = "up" }, M = {}, L = { pre = "down", inp = "down" }, U = { unarmed = true },
  D = { duck = true }, F = { inp = "left" }, B = { inp = "right" },
}
local function setup(gap, dk)
  local d = DEF[dk]
  local pre1 = d.pre
  if d.duck then pre1 = function(t) if t == 10 then return "down+jump" end; return t >= 10 and "down" or "" end end
  C.duel2(gap, { s1 = not d.unarmed, pre1 = pre1 })
end
local function definput(dk)
  local d = DEF[dk]
  if d.duck then return "down" end
  return d.inp
end
local GAPS = { 40, 60, 80, 100, 120, 160, 200, 240 }
return function(lab, glist)
  C = lab.include("s2_common"); C.setup(lab)
  glist = glist or GAPS
  for _, gap in ipairs(glist) do
    for _, dk in ipairs({ "H", "M", "L", "U", "D", "F", "B" }) do
      lab.section(("gap %d vs %s"):format(gap, dk))
      local best = {}
      local function try(fam, desc, commit, inp, n)
        setup(gap, dk)
        local seq, last = {}, nil
        local r = C.trial(n or 150, inp, definput(dk), { each = function(t) local x = C.sh(0); if x ~= last then last = x; seq[#seq+1] = t .. x end end })
        if r.d1 and not r.d0 then
          local b = best[fam]
          if not b then b = { n = 0, ks = {} }; best[fam] = b end
          b.n = b.n + 1
          b.ks[#b.ks + 1] = desc .. "=" .. r.d1
          if not b.t or r.d1 < b.t then b.t = r.d1; b.desc = desc; b.react = r.d1 - 1 - commit; b.seq = table.concat(seq, ",") end
        end
      end
      for _, h in ipairs(HS) do
        for s = 1, 40 do try("ST" .. HN[h], "s" .. s, s, C.sched({ { 1, 200, h }, { s, s, "attack" } })) end
        for s = 1, 60 do try("WS" .. HN[h], "s" .. s, s, C.sched({ { 1, 200, C.cat("right", h) }, { s, s, "attack" } })) end
        for s = 2, 60 do try("GL" .. HN[h], "s" .. s, s, C.sched({ { 1, s - 1, "right" }, { 1, 200, h }, { s, s, "attack" } })) end
        if gap <= 56 then
          for s = 2, 30 do try("FF" .. HN[h], "s" .. s, 1, C.sched({ { 1, 1, "down+jump" }, { 1, 200, C.cat("right", h) }, { s, s, "attack" } })) end
        end
        for _, j in ipairs({ 1, 6, 12, 20, 30 }) do
          for a = 1, 26 do try("JI" .. HN[h], "j" .. j .. "a" .. a, j, C.sched({ { 1, 200, C.cat("right", h) }, { j, j, "jump" }, { j + a, j + a, "attack" } })) end
        end
      end
      for _, s in ipairs({ 6, 10, 14, 20, 28, 36 }) do
        for a = 1, 20 do try("SL", "s" .. s .. "a" .. a, s, C.sched({ { 1, 200, "right" }, { s, 200, "down" }, { s, s, "jump" }, { s + a, s + a, "attack" } })) end
      end
      for _, aim in ipairs({ "N", "U1", "D2", "D5" }) do
        for s = 2, 40 do
          local l = { { 1, 200, "right" }, { s, s + 16, "attack" } }
          if aim == "U1" then l[#l + 1] = { s + 14, s + 14, "up" } end
          if aim == "D2" then l[#l + 1] = { s + 13, s + 14, "down" } end
          if aim == "D5" then l[#l + 1] = { s + 10, s + 14, "down" } end
          try("TH" .. aim, "s" .. s, s, C.sched(l), 200)
        end
      end
      local fams = {}
      for f, b in pairs(best) do fams[#fams + 1] = f end
      table.sort(fams, function(a, b) return best[a].t < best[b].t end)
      local line = {}
      for i, f in ipairs(fams) do
        local b = best[f]
        line[#line + 1] = ("%s:%s->K%d(n%d,r%d)[%s]"):format(f, b.desc, b.t, b.n, b.react, b.seq)
      end
      lab.note(("CELL gap=%d def=%s best: %s"):format(gap, dk, table.concat(line, " ")))
      for i, f in ipairs(fams) do
        if i <= 4 then lab.note(("  KS %s: %s"):format(f, table.concat(best[f].ks, " "))) end
      end
    end
  end
end
