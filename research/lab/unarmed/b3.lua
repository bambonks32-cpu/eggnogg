-- b3: aim mixups vs reacting defender; victim postures; simultaneous strikes / trades
local AIMS = { "mid", "up", "down" }
local function d(a) return a == "mid" and "" or a end
local function code(r)
  local a, v = r.p[0].dmg, r.p[1].dmg
  if a > 0 and v > 0 then return "T" end
  if v > 0 then return v >= 24 and "B" or "H" end
  if a > 0 then return "c" end
  return "."
end
return function(L) lab = L
  -- A1: attacker (settled mid) starts holding UP j ticks before the press; victim static at mid
  lab.section("A aim mixup")
  for _, kind in ipairs({ { "punch", 14 }, { "kick", 28 } }) do
    local line = ""
    for j = 0, 8 do
      setup(760, 1, 760 + kind[2], -1)
      local P = 20
      local r = rec(60, { { P, P, "attack" }, { P - j, 60, "up" } }, nil)
      line = line .. code(r)
    end
    N("MIX %s attacker holds up from press-j (j=0..8), victim static mid: %s", kind[1], line)
    -- A2: reacting victim: copies attacker's held direction with delay r
    for _, j in ipairs({ 1, 2, 3, 4, 6, 10 }) do
      local line2 = ""
      for rd = 0, 12 do
        setup(760, 1, 760 + kind[2], -1)
        local P = 20
        local in0 = { { P, P, "attack" }, { P - j, 60, "up" } }
        local in1 = function(t) if t - rd >= P - j then return "up" end return nil end
        local r = rec(60, in0, in1)
        line2 = line2 .. code(r)
      end
      N("REACT %s attacker up from press-%d; victim copies after delay 0..12: %s", kind[1], j, line2)
    end
  end
  -- B: victim postures (front and behind) vs punch/kick at each attacker aim
  lab.section("B postures")
  local P = 20
  local post = {
    stance = function(t) return nil end,
    duck = function(t) if t == 2 then return "down+jump" end return "down" end,
    crawl_in = function(t) if t == 2 then return "down+jump" end if t < 18 then return "down" end return "down+left" end,
    walk_in = function(t) if t >= P - 6 then return "left" end return nil end,
    walk_away = function(t) if t >= P - 6 then return "right" end return nil end,
    guard_up = function(t) return "up" end,
    guard_down = function(t) return "down" end,
  }
  for k = -14, 4, 2 do post["jump" .. k] = function(t) if t == P + k then return "jump" end return nil end end
  local names = { "stance", "guard_up", "guard_down", "duck", "crawl_in", "walk_in", "walk_away" }
  for k = -14, 4, 2 do names[#names + 1] = "jump" .. k end
  for _, kind in ipairs({ { "punch", 14 }, { "punch", 20 }, { "kick", 26 }, { "kick", 30 } }) do
    for _, beh in ipairs({ false, true }) do
      local cells = {}
      for _, nm in ipairs(names) do
        local line = ""
        for _, a in ipairs(AIMS) do
          setup(760, 1, 760 + kind[2], beh and 1 or -1)
          local in0 = { { P, P, "attack" } }
          if a ~= "mid" then in0[2] = { 1, 60, a } end
          local pf = post[nm]
          local in1 = function(t)
            local b = pf(t)
            -- attacker is always on the left: left = toward it
            return b
          end
          local r = rec(70, in0, in1)
          line = line .. code(r)
          if a == "mid" then
            cells[#cells + 1] = fmt("%s:%s/%s", nm, stseq(r.p[0]):gsub("%d+:", ""):sub(1, 30), r.p[1].st[#r.p[1].st] or "")
          end
        end
        N("POST %s gap=%d %s victim=%-10s aims(mid,up,down): %s", kind[1], kind[2], beh and "behind" or "front", nm, line)
      end
    end
  end
  -- C: simultaneous strikes / offsets, both update orders (P0 on the left, then P1 on the left)
  lab.section("C trades")
  for _, g in ipairs({ 14, 20, 24, 28, 31 }) do
    for _, order in ipairs({ "p0left", "p1left" }) do
      for _, aims in ipairs({ { "mid", "mid" }, { "up", "mid" }, { "up", "down" }, { "up", "up" } }) do
        local line = ""
        for off = -4, 4 do
          if order == "p0left" then setup(760, 1, 760 + g, -1) else setup(760 + g, -1, 760, 1) end
          local la, ra = aims[1], aims[2]   -- left player's aim, right player's aim
          local inL = { { P, P, "attack" } }
          if la ~= "mid" then inL[2] = { 1, 70, la } end
          local inR = { { P + off, P + off, "attack" } }
          if ra ~= "mid" then inR[2] = { 1, 70, ra } end
          local r
          if order == "p0left" then r = rec(70, inL, inR) else r = rec(70, inR, inL) end
          local L_, R_ = order == "p0left" and r.p[0] or r.p[1], order == "p0left" and r.p[1] or r.p[0]
          local c
          if L_.dmg > 0 and R_.dmg > 0 then c = "T" elseif R_.dmg > 0 then c = "L" elseif L_.dmg > 0 then c = "R" else c = "." end
          line = line .. c
        end
        N("TRADE gap=%d %s aims L=%s R=%s, R presses at offset -4..+4: %s (L=left player wins, R=right wins, T=both hit)", g, order, aims[1], aims[2], line)
      end
    end
  end
end
