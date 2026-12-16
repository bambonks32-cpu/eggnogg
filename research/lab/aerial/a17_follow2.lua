-- a17: (F) corrected landing frame data: first ENTRY into a new action after the press; (K) kick loops with real reactions;
-- (X) cross-up with turn first; (M) player 1 as the jumper vs player 0 as the jumper (mirror); (S) both jump on the same tick.
-- map: maps/blank24
return function(lab)
  local G, C, A = lab.include("common3").setup(lab)
  local function park1() lab.place(1, { x = 1040, facing = -1, sword = false }); lab.poke(1, 0x0D, "u8", 250) end
  ------------------------------------------------------------------ F
  lab.section("F2 frame data")
  local PRE = {
    { "arm-none", true, function(t) return t == 1 and "jump" or "" end },
    { "arm-fl9", true, function(t) return t == 1 and "jump" or (t == 9 and "attack" or "") end },
    { "arm-fl25", true, function(t) return t == 1 and "jump" or (t == 25 and "attack" or "") end },
    { "una-none", false, function(t) return t == 1 and "jump" or "" end },
    { "una-kick9", false, function(t) return t == 1 and "jump" or (t == 9 and "attack" or "") end },
    { "una-hop35", false, function(t) return t == 1 and "jump" or (t == 35 and "attack" or "") end },
  }
  local FOL = { "attack", "up+attack", "jump", "down+jump", "right+down+jump" }
  local ACT = { stab = 1, throw = 1, punch = 1, kick = 1, duck = 1 }
  for _, pre in ipairs(PRE) do
    lab.reset(); park1()
    lab.place(0, { x = 700, facing = 1, sword = pre[2] }); G.run(10)
    local base = lab.save()
    local L
    G.run(80, pre[3], nil, { each = function(t) if not L and t > 3 and lab.p(0).grounded then L = t end end })
    for _, fol in ipairs(FOL) do
      local cells = {}
      for P = -10, 12 do
        lab.load(base)
        local out
        local prev, pgnd = C.st(0), true
        local hold = fol:find("right") ~= nil
        G.run(L + 45, function(t)
          local s = pre[3](t)
          if t == L + P then s = G.join(s, fol) end
          if hold and t > L + P then s = G.join(s, "right+down") end
          return s
        end, nil, { each = function(t)
          local s = C.st(0)
          local g = lab.p(0).grounded
          if t >= L + P and not out then
            if ACT[s] and s ~= prev then
              out = C.sh(0) .. (s == "duck" and (math.abs(lab.p(0).vx) > 1 and "sl" or "dk") or "") .. ("%+d"):format(t - L)
            elseif s == "jump" and pgnd and not g and t > L then
              out = ("J%+d"):format(t - L)
            end
          end
          prev, pgnd = s, g
        end })
        cells[#cells + 1] = ("%+d:%s"):format(P, out or "-")
      end
      lab.note(("F2 %s L=%d | %s | %s"):format(pre[1], L, fol, table.concat(cells, " ")))
    end
  end
  ------------------------------------------------------------------ K kick loop: rejump + kick after every landing
  lab.section("K2 kick loop")
  for _, vic in ipairs({ "una", "mid" }) do
    for _, react in ipairs({ "idle", "away", "jump", "guardhi", "punch", "stab" }) do
      for _, q in ipairs({ 6, 9, 12, 15 }) do
        lab.reset()
        lab.place(0, { x = 760, facing = 1, sword = false })
        lab.place(1, { x = 800, facing = -1, sword = vic ~= "una" })
        G.run(20)
        local hits, hp0 = {}, 100
        local stunned_once = false
        local J = 1
        local landT
        local dead1
        G.run(400, function(t)
          local p = lab.p(0)
          if t == J then return "jump+right" end
          if t == J + 14 and J == 1 then return "attack+right" end
          if J > 1 and t == J + q then return "attack+right" end
          if t > J + 3 and p.grounded then
            -- buffered: press jump on the landing tick
            J = t + 1
            return "jump+right"
          end
          return "right"
        end, function(t)
          if C.st(1) == "stun" then stunned_once = true; return "" end
          if not stunned_once then return "" end
          if react == "away" then return "right" elseif react == "jump" then return (t % 2 == 0) and "right+jump" or "right"
          elseif react == "guardhi" then return "up" elseif react == "punch" then return (t % 3 == 0) and "left+attack" or "left"
          elseif react == "stab" then return (t % 3 == 0) and "attack" or "" end
          return ""
        end, { each = function(t)
          local h = C.hp(1)
          if h < hp0 then hits[#hits + 1] = ("-%d@%d"):format(hp0 - h, t); hp0 = h end
          if C.dead(1) and not dead1 then dead1 = t end
        end, stop = function(t) return dead1 or C.dead(0) end })
        lab.note(("K2 vic=%s react=%s q=%d: %s %s p0dead=%s"):format(vic, react, q, table.concat(hits, " "), dead1 and ("KILL@" .. dead1) or "", tostring(C.dead(0))))
      end
    end
  end
  ------------------------------------------------------------------ X cross-up: turn first, then attack
  lab.section("X2 cross-up")
  for _, def in ipairs({ "mid", "hi" }) do
    lab.table(("X2 cross-up vs %s: hold left from landing+P (rows), attack d ticks later (cols); p1 idle"):format(def), lab.range(-6, 6, 2), lab.range(0, 12, 2), function(P, d)
      lab.reset()
      local pre1 = A.def(def)
      lab.place(0, { x = 740, facing = 1, sword = true })
      lab.place(1, { x = 800, facing = -1, sword = true })
      G.run(20, nil, pre1)
      local L
      local c = G.trial(140, function(t)
        local p = lab.p(0)
        if not L and t > 15 and p.grounded then L = t end
        local x
        if t < 13 then x = "right" elseif t == 13 then x = "right+jump" elseif not L or t < L + P then x = "right" else x = "left" end
        if t >= 13 + 19 and not L then x = "left" end
        if L and t >= L + P then x = "left" end
        if L and t == L + P + d then x = "left+attack" end
        return x
      end, pre1 == "up" and "up" or nil)
      return c
    end, { corner = "P" })
  end
  ------------------------------------------------------------------ M mirror: who jumps (p0 or p1)
  lab.section("M mirror")
  local GAPS = lab.range(20, 74, 6)
  local KS = lab.range(1, 31, 3)
  local function jumpin(jumper, atk, vic, gap, k)
    lab.reset()
    local d = 1 - jumper
    local pre, din = A.def(vic)
    local x0 = 760
    local jx = jumper == 0 and x0 or x0 + gap
    local dx = jumper == 0 and x0 + gap or x0
    lab.place(jumper, { x = jx, facing = jumper == 0 and 1 or -1, sword = atk ~= "kick" })
    lab.place(d, { x = dx, facing = jumper == 0 and -1 or 1, sword = vic ~= "una" })
    local dir = jumper == 0 and "right" or "left"
    -- defender inputs in A.def are written for p1 facing left; guards are direction-free
    local landed
    local jin = function(t)
      local s = t == 1 and "jump" or ""
      if t > 2 and lab.p(jumper).grounded then landed = landed or t end
      if not landed then s = G.join(s, dir) end
      if atk ~= "none" and t == k then s = G.join(s, "attack") end
      return s
    end
    if jumper == 0 then
      G.run(20, nil, pre)
      local c = G.trial(100, jin, din)
      return c
    else
      G.run(20, pre, nil)
      local c = G.trial(100, din, jin)
      -- swap so that K always means "the jumper killed the defender"
      local sw = { K = "X", X = "K", k = "x", x = "k", S = "s", s = "S", ["-"] = "2" }
      local first = c:sub(1, 1)
      local rest = c:sub(2):gsub("d", "#"):gsub("D", "d"):gsub("#", "D")
      if tonumber(first) then first = "-" end
      return (sw[first] or first) .. rest
    end
  end
  for _, atk in ipairs({ "none", "fleche", "kick" }) do
    for _, vic in ipairs({ "mid", "hi", "una" }) do
      local t0 = lab.table(("M jumper p0 atk=%s vic=%s"):format(atk, vic), GAPS, KS, function(g, k) return jumpin(0, atk, vic, g, k) end, { corner = "gap" })
      local t1 = lab.table(("M jumper p1 atk=%s vic=%s (codes swapped to the jumper's view)"):format(atk, vic), GAPS, KS, function(g, k) return jumpin(1, atk, vic, g, k) end, { corner = "gap" })
      local diff = {}
      for r = 1, #GAPS do for c = 1, #KS do if t0[r][c] ~= t1[r][c] then diff[#diff + 1] = ("g%d/k%d:%s|%s"):format(GAPS[r], KS[c], t0[r][c], t1[r][c]) end end end
      lab.note(("M atk=%s vic=%s: %d differing cells %s"):format(atk, vic, #diff, table.concat(diff, " ")))
    end
  end
  ------------------------------------------------------------------ S both jump on the same tick
  lab.section("S same tick")
  for _, cfg in ipairs({ { true, true, 1, 1 }, { false, false, 1, 1 }, { false, true, 1, 1 }, { true, false, 1, 1 } }) do
    local cells = {}
    for _, gap in ipairs(lab.range(20, 110, 6)) do
      for _, k in ipairs({ 0, 3, 6, 9, 12, 15, 18 }) do
        lab.reset()
        lab.place(0, { x = 760, facing = 1, sword = cfg[1] })
        lab.place(1, { x = 760 + gap, facing = -1, sword = cfg[2] })
        G.run(20)
        local function ji(dir)
          local landed
          return function(t)
            local s = t == 1 and "jump" or ""
            s = G.join(s, dir)
            if k > 0 and t == k then s = G.join(s, "attack") end
            return s
          end
        end
        local c = G.trial(90, ji("right"), ji("left"))
        cells[#cells + 1] = c
      end
    end
    local cnt = {}
    for _, c in ipairs(cells) do local f = c:sub(1, 1); cnt[f] = (cnt[f] or 0) + 1 end
    local s = {}
    for f, n in pairs(cnt) do s[#s + 1] = f .. n end
    table.sort(s)
    lab.note(("S p0 armed=%s p1 armed=%s, same jump tick and same attack tick (gap 20-110 x k 0-18): %s"):format(tostring(cfg[1]), tostring(cfg[2]), table.concat(s, " ")))
  end
end
