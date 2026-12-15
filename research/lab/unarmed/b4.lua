-- b4: fastest kill search (beam search over strike macros) vs a passive victim; trace of predecessor's pattern A
return function(L) lab = L
  -- trace pattern A (gap 28 front) to understand the fast kick chain
  -- beam search
  local function free(i) local s = S(i); return s == "stance" or s == "run" end
  local AIM = "up"
  -- a macro: pre-input string for n ticks, then the strike input on one tick; run until attacker is free again (max 60)
  local function macros()
    local m = {}
    for _, n in ipairs({ 0, 1, 2, 3, 4, 5, 6, 8, 10, 12, 15, 18, 22 }) do
      for _, pre in ipairs({ { "w", "" }, { "tw", "right" }, { "bk", "left" } }) do
        if not (n == 0 and pre[1] ~= "w") then
          m[#m + 1] = { pre[1] .. n .. ".std", n, AIM .. (pre[2] ~= "" and "+" .. pre[2] or ""), AIM .. "+attack" }
          m[#m + 1] = { pre[1] .. n .. ".hop", n, AIM .. (pre[2] ~= "" and "+" .. pre[2] or ""), "down+right+jump+attack" }
        end
      end
    end
    return m
  end
  local M = macros()
  local function search(label, x0, f0, x1, f1, depth, B)
    setup(x0, f0, x1, f1)
    local beam = { { blob = lab.save(), t = 0, hp = HP(1), path = "" } }
    local best
    for dlev = 1, depth do
      local nxt = {}
      for _, st in ipairs(beam) do
        for _, mc in ipairs(M) do
          lab.load(st.blob)
          local t = st.t
          local hp0 = HP(1)
          if mc[2] > 0 then lab.run(mc[2], mc[3] ~= "" and mc[3] or nil, nil, { log = false }) end
          lab.run(1, mc[4], nil, { log = false })
          local dead
          -- run until attacker free again (or victim dead)
          local n = lab.run(70, AIM, nil, { log = false, stop = function(tt) if lab.p(1).dead then dead = tt; return true end
            return tt > 2 and free(0) end })
          local tot = t + mc[2] + 1 + n
          if dead then
            local kt = t + mc[2] + 1 + dead
            if not best or kt < best.t then best = { t = kt, path = st.path .. " " .. mc[1] } end
          elseif HP(1) < hp0 then
            nxt[#nxt + 1] = { blob = lab.save(), t = tot, hp = HP(1), path = st.path .. " " .. mc[1] .. "@" .. (t + mc[2] + 1) }
          end
        end
      end
      table.sort(nxt, function(a, b) if a.hp ~= b.hp then return a.hp < b.hp end return a.t < b.t end)
      -- keep diversity: prune to B but prefer lower t at each hp
      beam = {}
      for i = 1, math.min(B, #nxt) do beam[i] = nxt[i] end
      if #beam == 0 then break end
    end
    if best then N("BEST %s kill at tick %d via%s", label, best.t, best.path) else N("BEST %s no kill within depth", label) end
  end
  lab.section("B kill search")
  search("front gap12 (victim mid guard, attacker aims up)", 760, 1, 772, -1, 5, 15)
  search("front gap28", 760, 1, 788, -1, 5, 15)
  search("behind gap12", 760, 1, 772, 1, 4, 15)
  search("behind gap28", 760, 1, 788, 1, 4, 15)
  search("round start 760/824 front", 760, 1, 824, -1, 5, 15)
  search("front gap12 wall (victim cornered right)", 1020, 1, 1032, -1, 5, 15)
  search("behind gap12 wall", 1020, 1, 1032, 1, 4, 15)
end
