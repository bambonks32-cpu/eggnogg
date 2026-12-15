local C
local G = { up = "up", mid = "", down = "down" }
return function(lab)
  C = lab.include("common"); C.setup(lab)
  lab.section("A round start: hold right+G from t1, tap attack at a; p1 passive mid / copies guard (delay 3) / holds up")
  for _, gd in ipairs({ "up", "down" }) do
    for _, dfn in ipairs({ "passive", "copy3", "up", "stab50" }) do
      local row = {}
      for a = 1, 14 do
        lab.reset()
        local hist = {}
        local d1 = function(t)
          if dfn == "passive" then return "" end
          if dfn == "up" then return "up" end
          if dfn == "stab50" then local gap = lab.p(1).x - lab.p(0).x; return (gap <= 50 and not hist.s) and (function() hist.s = true; return "attack" end)() or "" end
          hist[t] = C.guard(0); local g = hist[t - 3]; if g and g < -10 then return "up" elseif g and g > 10 then return "down" end; return ""
        end
        local r = C.go(80, C.taps("right+" .. gd, {a}), d1)
        row[#row+1] = a .. "=" .. C.oc(r)
      end
      lab.note(("attacker %s vs %s: %s"):format(gd, dfn, table.concat(row, " ")))
    end
  end
  lab.section("B fresh-press disarm window vs gap: p0 holds up from t1, attack at a; cell D=disarm U=stun-only b=block")
  lab.table("disarm window", lab.range(8, 28, 4), lab.range(1, 12, 1), function(gap, a)
    C.duel(gap)
    local r = C.go(50, C.taps("up", {a}), nil)
    return r.l1 and "D" or (r.fs1 and "U" or (r.fs0 and "u0" or (r.d1 and "K" or ".")))
  end, { corner = "gap\\a" })
  lab.section("B2 disarm window with p1 as presser (p1 on the right)")
  lab.table("disarm window p1", { 14, 20, 26 }, lab.range(1, 12, 1), function(gap, a)
    C.duel(gap)
    local r = C.go(50, nil, C.taps("down", {a}))
    return r.l0 and "D" or (r.fs0 and "U" or (r.fs1 and "u1" or "."))
  end, { corner = "gap\\a" })
  lab.section("C fleche guard: forced run from gap 80, hold G for the whole run, tap at t2; vs mid guard; vs up; vs down")
  for _, gd in ipairs({ "up", "mid", "down" }) do
    local row = {}
    for _, g1 in ipairs({ "up", "mid", "down" }) do
      C.duel(80, { pre1 = G[g1] })
      local r = C.go(80, function(t) local base = "right" .. ((G[gd] ~= "") and ("+" .. G[gd]) or ""); if t == 1 then return base .. "+down+jump" end; if t == 2 then return base .. "+attack" end; return base end, G[g1])
      row[#row+1] = "vs " .. g1 .. "=" .. C.oc(r)
    end
    lab.note("fleche with " .. gd .. ": " .. table.concat(row, "  "))
  end
  lab.section("D disarmed sword landing over 60 seeds (press disarm gap 20 at t3): final sword x,y after 120 ticks; victim x")
  local xs = {}
  for seed = 1, 60 do
    C.duel(20)
    mod.game.set_rng_seed(seed); lab.poke(0x496DA0, 0, "u32", seed * 7919)
    lab.run(120, C.taps("up", {3}), nil, { log=false })
    local sw = C.loose_swords()[1]
    xs[#xs+1] = sw and ("%.0f"):format(sw.x - lab.p(0).x) or "-"
  end
  lab.note("sword x minus attacker x: " .. table.concat(xs, " "))
  lab.section("E unarmed victim of disarm: does the victim reach his own sword first? victim runs toward the sword after stun")
  C.duel(20)
  local got
  local r = C.go(200, function(t) return (t <= 3) and ((t == 3) and "up+attack" or "up") or "" end, function(t, lab)
    local sw = C.loose_swords()[1]; if not sw then return "" end
    return (sw.x < lab.p(1).x) and "left" or "right" end, { each = function(t) if not got and C.armed(1) then got = t end end })
  lab.note(("victim re-armed at %s (attacker idle), outcome %s"):format(tostring(got), C.oc(r)))
end
