local C
local G = { up = "up", mid = "", down = "down" }
local GN = { "up", "mid", "down" }
return function(lab)
  C = lab.include("common"); C.setup(lab)
  local function stabstarts(n, in0)
    local s = {}
    lab.run(n, in0, nil, { log=false, each=function(t) if C.st(0) == "stab" and C.timer(0) == 0 then s[#s+1] = t end end })
    return s
  end
  lab.section("A chain: stab at 1, second press at k")
  local row = {}
  for k = 2, 32 do C.duel(200); local s = stabstarts(70, { {1,1,"attack"}, {k,k,"attack"} }); row[#row+1] = k .. ":" .. table.concat(s, "/") end
  lab.note(table.concat(row, " "))
  lab.section("A2 hold attack (no release): starts; press every k: starts in 120")
  for _, k in ipairs({0, 2, 3, 5, 10, 12, 13, 14, 23, 24}) do
    C.duel(200)
    local s = stabstarts(120, function(t) if k == 0 then return "attack" end return ((t-1) % k == 0) and "attack" or "" end)
    lab.note(("every %d: %s"):format(k, table.concat(s, ",")))
  end
  lab.section("B reach: attacker guard (rows) vs IDLE UNARMED / armed guard; gap at press; cell = outcome (K<t> death tick)")
  for _, g1 in ipairs({ "unarmed", "up", "mid", "down" }) do
    lab.table("reach vs " .. g1, GN, lab.range(36, 46, 1), function(g0, gap)
      C.duel(gap, { pre0 = G[g0], pre1 = g1 ~= "unarmed" and G[g1] or nil, s1 = g1 ~= "unarmed" })
      return C.oc(C.go(40, C.taps(G[g0], {1}), g1 ~= "unarmed" and G[g1] or nil))
    end, { corner = "atk\\gap" })
  end
  lab.section("C stab vs stab: p0 stab at 10, p1 stab at 10+k; same guard mid; gaps; also p0/p1 swapped sides (p1 on left)")
  for _, swap in ipairs({ false, true }) do
    for _, gp in ipairs({ { "mid", "mid" }, { "up", "mid" }, { "mid", "down" }, { "up", "down" } }) do
      lab.table(("swap=%s p0 %s vs p1 %s"):format(tostring(swap), gp[1], gp[2]), lab.range(20, 60, 4), lab.range(-8, 8, 1), function(gap, k)
        if swap then
          lab.reset()
          lab.place(1, { x = 760, facing = 1, sword = true }); lab.place(0, { x = 760 + gap, facing = -1, sword = true })
          lab.run(20, G[gp[1]], G[gp[2]], { log=false })
        else C.duel(gap, { pre0 = G[gp[1]], pre1 = G[gp[2]] }) end
        local r = C.go(60, C.taps(G[gp[1]], {10}), C.taps(G[gp[2]], {10 + k}))
        local s = (r.d0 and ("x" .. r.d0) or "") .. (r.d1 and ("k" .. r.d1) or "")
        if s == "" then s = (r.fs0 and "u0" or "") .. (r.fs1 and "u1" or "") .. (r.l0 and "d0" or "") .. (r.l1 and "d1" or "") end
        return s == "" and "." or s
      end, { corner = "gap\\k" })
    end
  end
  lab.section("D from behind: p1 faces away (right), p0 stabs at gap g; p1 armed / unarmed")
  for _, s1 in ipairs({ true, false }) do
    local row = {}
    for gap = 10, 46, 3 do
      C.duel(gap, { f1 = 1, s1 = s1 })
      local r = C.go(40, C.taps("", {1}), nil)
      row[#row+1] = gap .. "=" .. C.oc(r)
    end
    lab.note(("p1 armed=%s: %s"):format(tostring(s1), table.concat(row, " ")))
  end
end
