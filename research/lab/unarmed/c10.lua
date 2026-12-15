-- c10: the armed defender's counters: p1 armed (guard mid / up / down) stabs at tick s while unarmed p0 approaches
local function acode(r, v)
  local dis = not lab.p(v).sword
  if r.vdead and r.adead then return "T" end
  if r.vdead then return "K" end
  if r.adead then return "X" end
  if dis then return r.vlost > 0 and "E" or "D" end
  if r.vlost > 0 then return "h" end
  return "."
end
return function(L) lab = L
  local APP = {
    { "hop stance g28", 28, { { 1, 1, "down+T+jump+attack" } } },
    { "hop run4 g36", 40, { { 1, 4, "T" }, { 5, 5, "T+attack" } } },
    { "airkick k15 g44", 44, { { 1, 1, "T+jump" }, { 1, 30, "T" }, { 15, 15, "attack" } } },
    { "airkick k20 g48", 48, { { 1, 1, "T+jump" }, { 1, 30, "T" }, { 20, 20, "attack" } } },
    { "jumpover g28", 28, { { 1, 1, "T+jump" }, { 1, 40, "T" } } },
    { "slide from 90", 90, { { 1, 25, "T" }, { 26, 26, "down+jump" }, { 26, 80, "down" } } },
  }
  for _, g in ipairs({ { "mid", nil }, { "up", "up" }, { "down", "down" } }) do
    for _, ap in ipairs(APP) do
      local s = ""
      for st = -2, 36, 2 do
        setup2(0, 650, 1, 1, 650 + ap[2], -1, false, true)
        local iv
        if st < 0 then iv = g[2] else iv = { { 1, 120, g[2] or "" }, { st + 1, st + 1, (g[2] and (g[2] .. "+") or "") .. "attack" } } end
        if iv and type(iv) == "table" and iv[1][3] == "" then table.remove(iv, 1) end
        local r = trial(0, 1, ap[3], iv, 120)
        s = s .. acode(r, 1)
      end
      N("COUNTER guard=%-4s %-16s stab at s=none,0..36/2: %s", g[1], ap[1], s)
    end
  end
end
