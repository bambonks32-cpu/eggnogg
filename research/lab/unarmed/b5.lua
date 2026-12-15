-- b5: dissect the hop kick (sprite 60) seen in pattern A
local function code(r)
  local a, v = r.p[0].dmg, r.p[1].dmg
  if a > 0 and v > 0 then return "T" end
  if v > 0 then return v >= 50 and "B" or (v >= 25 and "K" or "h") end
  if a > 0 then return "c" end
  return "."
end
return function(L) lab = L
  -- A: entry inputs from stance / walk / run (victim far away)
  lab.section("A entry")
  local combos = { "attack", "right+attack", "jump+attack", "right+jump+attack", "down+jump+attack", "down+right+jump+attack",
    "down+right+attack", "down+attack", "up+attack", "up+right+jump+attack" }
  local starts = { stance = 0, walk3 = 3, run10 = 10, run30 = 30 }
  for _, sn in ipairs({ "stance", "walk3", "run10", "run30" }) do
    for _, c in ipairs(combos) do
      setup(600, 1, 1000, -1)
      local pre = starts[sn]
      if pre > 0 then lab.run(pre, "right", nil, { log = false }) end
      local p = lab.p(0)
      local x0, s0 = p.x, S(0)
      local seq, miny, dur = {}, p.y, nil
      local first
      lab.run(60, { { 1, 1, c } }, nil, { log = false, each = function(t)
        local q = lab.p(0)
        if t == 1 then first = fmt("%s sp%d c89=%d vx%.2f", S(0), q.sprite, F(0, 0x89, "i8"), q.vx) end
        if q.y < miny then miny = q.y end
        local s = S(0)
        if seq[#seq] == nil or seq[#seq]:match(":(%a+)") ~= s then seq[#seq + 1] = t .. ":" .. s end
      end })
      N("ENTRY from=%s(%s, vx%.2f) input=%s first=[%s] seq=%s rise=%.1f dx60=%.1f", sn, s0, p.vx, c, first or "", table.concat(seq, " "), p.y - miny, lab.p(0).x - x0)
    end
  end
  -- B: chain timing: start a hop kick (down+right+jump+attack from stance), then press the same combo once at tick k
  lab.section("B chain timing")
  setup(600, 1, 1000, -1)
  local land
  lab.run(40, { { 1, 1, "down+right+jump+attack" } }, nil, { log = false, each = function(t) local q = lab.p(0); if not land and t > 2 and q.grounded then land = t end end })
  N("hop kick from stance lands at tick %s", tostring(land))
  for _, c in ipairs({ "down+right+jump+attack", "attack", "jump", "jump+attack", "right+attack", "down+jump" }) do
    local line = ""
    for k = 8, 30 do
      setup(600, 1, 1000, -1)
      local second
      lab.run(50, { { 1, 1, "down+right+jump+attack" }, { k, k, c } }, nil, { log = false, each = function(t)
        if t > 3 and not second and F(0, 0x89, "i8") >= 37 and S(0) == "kick" then second = t end end })
      line = line .. (second and string.char(48 + (second % 10)) or ".")
    end
    N("CHAIN press %-24s at k=8..30 (digit = tick%%10 when a new hop kick starts): %s", c, line)
  end
  -- C: hop kick vs victim guard / posture, front/behind, gap sweep
  lab.section("C hop kick vs postures")
  local post = { mid = nil, up = "up", down = "down" }
  for _, beh in ipairs({ false, true }) do
    for _, vp in ipairs({ "mid", "up", "down", "duck", "jumpE", "jumpL" }) do
      local line = ""
      for g = 10, 60, 2 do
        setup(760, 1, 760 + g, beh and 1 or -1)
        local in1
        if vp == "up" or vp == "down" then in1 = vp
        elseif vp == "duck" then in1 = { { 1, 70, "down" }, { 1, 1, "down+jump" } }
        elseif vp == "jumpE" then in1 = { { 1, 1, "jump" } }
        elseif vp == "jumpL" then in1 = { { 6, 6, "jump" } } end
        -- duck needs time: delay attacker by 0 (duck entered on tick 1; strike pressed at tick 1 too)
        local r = rec(60, { { 1, 1, "down+right+jump+attack" } }, in1)
        line = line .. code(r)
      end
      N("HOPVS %s victim=%-5s gap 10..60 step2: %s", beh and "behind" or "front", vp, line)
    end
  end
  -- D: chain vs escapes (victim held guard during stun, jump mash, duck)
  lab.section("D chain escapes")
  local esc = {
    passive = function(t) return nil end,
    guard_up = function(t) return "up" end,
    guard_down = function(t) return "down" end,
    jumpmash = function(t) return (t % 2 == 0) and "jump" or nil end,
    upjumpmash = function(t) return (t % 2 == 0) and "up+jump" or "up" end,
    backrun = function(t) return "right" end,
    duckmash = function(t) return (t % 2 == 0) and "down+jump" or "down" end,
    atkmash = function(t) return (t % 2 == 0) and "attack" or nil end,
    towardatk = function(t) return (t % 2 == 0) and "left+attack" or "left" end,
  }
  for _, g in ipairs({ 28, 40 }) do
    for _, en in ipairs({ "passive", "guard_up", "guard_down", "jumpmash", "upjumpmash", "backrun", "duckmash", "atkmash", "towardatk" }) do
      setup(760, 1, 760 + g, -1)
      local e = esc[en]
      local r = rec(240, function(t) return (t % 2 == 1) and "down+right+jump+attack" or "down+right" end, function(t) if t < 10 then return nil end return e(t) end)
      N("CHAINESC gap=%d escape=%-10s vic hits[%s] dead=%s | att hits[%s]", g, en, hs(r.p[1]), tostring(r.p[1].dead), hs(r.p[0]))
    end
  end
end
