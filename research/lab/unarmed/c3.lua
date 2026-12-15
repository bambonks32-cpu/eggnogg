-- c3: knockback influence (DI) and stun exits (karate arena, flat)
local KN = {
  { "punchU", 14, false, { { 1, 200, "up" }, { 4, 4, "up+attack" } } },
  { "kickU", 28, false, { { 1, 200, "up" }, { 4, 4, "up+attack" } } },
  { "kickB", 28, true, { { 1, 1, "attack" } } },
  { "hop", 28, false, { { 1, 1, "down+T+jump+attack" } } },
  { "airkick", 50, false, { { 1, 1, "T+jump" }, { 1, 14, "T" }, { 15, 15, "attack" } } },
}
return function(L) lab = L
  lab.section("A knockback vs victim input")
  for _, kn in ipairs(KN) do
    -- reference hit tick
    setup2(0, 760, 1, 1, 760 + kn[2], kn[3] and 1 or -1)
    local r0 = trial(0, 1, kn[4], nil, 100)
    local h = tonumber((r0.hits[1] or "0/0"):match("(%d+)/"))
    local out = {}
    for _, vi in ipairs({ "none", "T", "A", "up", "down", "jump", "T+jump", "down+jump" }) do
      for _, when in ipairs({ "pre", "post" }) do
        setup2(0, 760, 1, 1, 760 + kn[2], kn[3] and 1 or -1)
        local vx0 = lab.p(1).x
        local stun, vxh, xh = 0, nil, nil
        local inp = nil
        if vi ~= "none" then
          inp = function(t) if when == "pre" or t > h then return vi end end
        end
        local r = trial(0, 1, kn[4], inp, 100, { vdirf = -1, each = function(t) if S(1) == "stun" then stun = stun + 1 end
          if t == h then vxh = lab.p(1).vx; xh = lab.p(1).x end end })
        -- victim "T" means toward the attacker = left (victim facing -1 front). For behind victims (facing 1) T resolves as left too (vdirf=-1)
        out[#out + 1] = fmt("%s/%s:dx%.1f(st%d)%s", vi, when, r.vfx - (xh or vx0), stun, r.vlost > 0 and "" or "!nohit")
      end
    end
    N("KNOCK %-7s hit t%d | %s", kn[1], h, table.concat(out, " "))
  end
  lab.section("B stun exit")
  for _, kn in ipairs(KN) do
    setup2(0, 760, 1, 1, 760 + kn[2], kn[3] and 1 or -1)
    local stend
    local r0 = trial(0, 1, kn[4], nil, 100, { each = function(t) if S(1) == "stun" then stend = t end end })
    local h = tonumber((r0.hits[1] or "0/0"):match("(%d+)/"))
    N("STUN %s: hit t%d, last stun tick %s (victim states %s)", kn[1], h, tostring(stend), "")
    for _, act in ipairs({ "jump", "attack", "T", "down+jump", "A" }) do
      local s = ""
      for k = -4, 32 do
        setup2(0, 760, 1, 1, 760 + kn[2], kn[3] and 1 or -1)
        local first
        local base = nil
        trial(0, 1, kn[4], { { h + k, h + k, act } }, 80, { vdirf = -1, each = function(t)
          if t >= h + k and not first then
            local st = S(1)
            if st ~= "stun" and st ~= "stance" then first = t end
            if act == "T" or act == "A" then if st == "run" or (st == "stance" and math.abs(lab.p(1).vx) > 0.15 and t > h + 1) then first = first or t end end
          end end })
        if first then
          local dly = first - h
          s = s .. (dly < 10 and tostring(dly) or string.char(87 + math.min(dly, 35)))
        else s = s .. "." end
      end
      N("EXIT %-7s action=%-9s press at hit%+d..+32 -> action starts at hit+N (digit/letter a=10..): %s", kn[1], act, -4, s)
    end
  end
end
