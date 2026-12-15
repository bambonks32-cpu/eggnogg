local C
local G = { up = "up", mid = "", down = "down" }
return function(lab)
  C = lab.include("common"); C.setup(lab)
  lab.section("A whiff punish: p1 (guard up) whiffs a stab at gap W; p0 (mid) stabs k ticks after p1's press; cell outcome")
  lab.table("whiff punish", { 46, 50, 54, 58 }, lab.range(0, 30, 2), function(W, k)
    C.duel(W, { pre1 = "up" })
    return C.oc(C.go(70, C.taps("", {5 + k}), C.taps("up", {5})))
  end, { corner = "gap\\k" })
  lab.section("A2 whiff punish same guard (both mid): p0 stabs k after p1's whiff")
  lab.table("whiff punish same guard", { 46, 50, 54 }, lab.range(0, 30, 2), function(W, k)
    C.duel(W)
    return C.oc(C.go(70, C.taps("", {5 + k}), C.taps("", {5})))
  end, { corner = "gap\\k" })
  lab.section("B retreat stab: p0 holds left (away) and taps attack at t (fencing backpedal), p1 at gap 40 (guard up); facing after, kill?")
  for _, t0 in ipairs({ 1, 5, 10, 20 }) do
    C.duel(40, { pre1 = "up" })
    local r = C.go(40, function(t) return "left" .. ((t == t0) and "+attack" or "") end, "up")
    lab.note(("hold left, attack t%d: %s seq %s facing %d"):format(t0, C.oc(r), C.seq(r, 0), lab.p(0).facing))
  end
  lab.section("B2 turned away: p0 faces away from p1 (facing left), taps attack with/without right held")
  for _, h in ipairs({ "", "right", "left" }) do
    C.duel(30, { f0 = -1, pre1 = "up" })
    local r = C.go(40, C.taps(h, {1}), "up")
    lab.note(("facing away, hold '%s' + attack: %s facing %d"):format(h, C.oc(r), lab.p(0).facing))
  end
  lab.section("C point-blank fleche / throw-cancel: p0 runs (forced) from gap G; tap attack at once; vs mid/up guard")
  for _, g1 in ipairs({ "mid", "up" }) do
    local row = {}
    for _, Gp in ipairs({ 14, 20, 26, 32, 40, 50, 58 }) do
      C.duel(Gp, { pre1 = G[g1] })
      local r = C.go(60, function(t) if t == 1 then return "down+right+jump" end; if t == 2 then return "right+attack" end; return "right" end, G[g1])
      row[#row+1] = Gp .. "=" .. C.oc(r) .. "/" .. C.seq(r, 0)
    end
    lab.note(g1 .. ": " .. table.concat(row, " "))
  end
  lab.section("D stun details: self-offbalance (p0 mid attacks p1 up at gap 20 t1); p0 inputs during stun")
  local tests = {
    jumpbuf = function(t) return (t == 28) and "jump" or "" end,
    jumpback = function(t) return (t >= 20 and t <= 40) and (((t == 28) and "left+jump") or "left") or "" end,
    attackbuf = function(t) return (t == 28) and "attack" or "" end,
    guardup = function(t) return "up" end,
    none = function(t) return "" end,
  }
  for _, nm in ipairs({ "none", "jumpbuf", "jumpback", "attackbuf", "guardup" }) do
    C.duel(20, { pre1 = "up" })
    local r = C.go(60, function(t) local s = tests[nm](t); if t == 1 then s = s .. "+attack" end; return s end, "up", { each = function() end })
    lab.note(("%s: p0 seq %s stun %d ticks from %s, p0 x=%.1f guard=%.1f"):format(nm, C.seq(r, 0), r.stun0, tostring(r.fs0), lab.p(0).x, C.guard(0)))
  end
  lab.section("D2 punish a self-offbalanced opponent: p0 offbalances itself at t1 (gap 20, p1 up); p1 then holds G and stabs at t s")
  lab.table("punish", { "up", "mid", "down" }, lab.range(2, 34, 4), function(g, s)
    C.duel(20, { pre1 = "up" })
    local r = C.go(80, C.taps("", {1}), function(t) local h = (t < 2) and "up" or G[g]; if t == s then h = h .. "+attack" end; return h end)
    return C.oc(r)
  end, { corner = "p1g\\s" })
  lab.table("punish by walking in with guard G (no attack)", { "up", "mid", "down" }, { 1 }, function(g)
    C.duel(20, { pre1 = "up" })
    local r = C.go(80, C.taps("", {1}), function(t) if t < 2 then return "up" end; return G[g] .. "+left" end)
    return C.oc(r)
  end)
  lab.section("E press then walk: p0 holds up+right (press + push) vs idle mid p1 gap 20: does pressing push p1? positions")
  C.duel(20)
  local v = {}
  lab.run(60, "up+right", nil, { log=false, each=function(t) if t % 5 == 0 then v[#v+1] = ("t%d %.1f/%.1f g%.0f/%.0f %s%s"):format(t, lab.p(0).x, lab.p(1).x, C.guard(0), C.guard(1), C.sh(0), C.sh(1)) end end })
  lab.note(table.concat(v, " | "))
  lab.section("F hitstop buffering: p0 kills p1 at gap 20 (t1); presses attack at t k during the freeze; next stab start")
  local row = {}
  for k = 2, 12 do
    C.duel(20, { s1 = false })
    local s = {}
    lab.run(40, C.taps("", {1, k}), nil, { log=false, each=function(t) if C.st(0) == "stab" and C.timer(0) == 0 then s[#s+1] = t end end })
    row[#row+1] = k .. ":" .. table.concat(s, "/")
  end
  lab.note(table.concat(row, " "))
end
