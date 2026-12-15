local C
local G = { up = "up", mid = "", down = "down" }
local GN = { "up", "mid", "down" }
return function(lab)
  C = lab.include("common"); C.setup(lab)
  lab.section("A walk skewer: walker W holds toward + guard gw; idle I holds guard gi; 4 configs of (walker index, walker side)")
  for _, cfg in ipairs({ { 0, "L" }, { 0, "R" }, { 1, "L" }, { 1, "R" } }) do
    local W, side = cfg[1], cfg[2]
    local I = 1 - W
    lab.table(("walker p%d on %s"):format(W, side), GN, GN, function(gw, gi)
      lab.reset()
      local wx, ix = (side == "L") and 760 or 800, (side == "L") and 800 or 760
      lab.place(W, { x = wx, facing = (side == "L") and 1 or -1, sword = true })
      lab.place(I, { x = ix, facing = (side == "L") and -1 or 1, sword = true })
      local inp = {}
      inp[W] = G[gw] .. ((G[gw] ~= "") and "+" or "") .. ((side == "L") and "right" or "left")
      inp[I] = G[gi]
      lab.run(1, G[gw], G[gi], { log=false })
      for k = 1, 8 do lab.run(1, G[gw], G[gi], { log=false }) end
      local r = C.go(60, inp[0], inp[1])
      local wd, id = r.d1, r.d0
      if W == 0 then wd, id = r.d0, r.d1 end
      return (wd and ("W" .. wd) or "") .. (id and ("I" .. id) or "") .. ((not wd and not id) and "." or "")
    end, { corner = "walker\\idle" })
  end
  lab.section("A2 both walk toward each other, guards differ: who dies (p0 left)")
  lab.table("both walk", GN, GN, function(g0, g1)
    C.duel(40, { pre0 = G[g0], pre1 = G[g1] })
    local r = C.go(60, G[g0] .. "+right", G[g1] .. "+left")
    return C.oc(r)
  end)
  lab.section("A3 idle reacts: p0 walks with up from gap 40; p1 switches to up after p0's guard passes -20 + d ticks")
  local row = {}
  for d = 0, 20, 2 do
    C.duel(40)
    local seen
    local r = C.go(60, "up+right", function(t) if not seen and C.guard(0) < -20 then seen = t end; if seen and t >= seen + d then return "up" end; return "" end)
    row[#row+1] = d .. "=" .. C.oc(r)
  end
  lab.note(table.concat(row, " "))
  lab.section("B round start (reset positions x=760/824, both armed, p1 passive mid guard): fastest kill strategies")
  local function rs(name, in0, in1)
    lab.reset()
    local r = C.go(150, in0, in1 or "")
    lab.note(("%-40s -> %s  seq0 %s"):format(name, C.oc(r), C.seq(r, 0)))
    return r
  end
  rs("walk right+up", "right+up")
  rs("walk right+down", "right+down")
  rs("walk right (mid)", "right")
  for _, a in ipairs({ 8, 10, 12, 14, 15, 16, 18, 20 }) do rs("walk right+up, stab at " .. a, C.taps("right+up", {a})) end
  for _, a in ipairs({ 1, 3, 5, 8 }) do rs("down+right+jump t1 run, attack tap t" .. a, function(t) if t == 1 then return "down+right+jump" end; if t == a and a > 1 then return "right+attack" end; return "right" end) end
  rs("forced run + up held", function(t) if t == 1 then return "down+right+jump" end; return "right+up" end)
  rs("forced run + down held", function(t) if t == 1 then return "down+right+jump" end; return "right+down" end)
  rs("jump right t1", function(t) if t == 1 then return "right+jump" end; return "right" end)
  for _, a in ipairs({ 2, 4, 6, 8, 10 }) do rs("jump right t1, air attack tap t" .. a, function(t) local s = "right"; if t == 1 then s = s .. "+jump" end; if t == a then s = s .. "+attack" end; return s end) end
  rs("p0 nothing, p1 walks left+up", "", "left+up")
  lab.section("B2 round start vs a defender who copies the attacker's guard (reacts after d ticks)")
  for _, d in ipairs({ 1, 3, 5, 8, 12 }) do
    lab.reset()
    local hist = {}
    local r = C.go(150, "right+up", function(t) hist[t] = C.guard(0); local g = hist[t - d]; if g and g < -10 then return "up" elseif g and g > 10 then return "down" end; return "" end)
    lab.note(("copy delay %d: %s"):format(d, C.oc(r)))
  end
end
