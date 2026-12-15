local L = dofile("Z:/tmp/claude-0/-home-user-eggnogg/3ee48153-4d43-5b06-8e6e-24cc9bd4dadc/scratchpad/lab/swords/lib.lua")
local G = { up = "up", mid = nil, down = "down" }
local GN = { "up", "mid", "down" }
local function inp(hold, taps)
  return function(t)
    local s = hold or ""
    for _, k in ipairs(taps or {}) do if k == t then s = s .. "+attack" end end
    return s
  end
end
return function(lab)
  L.setup(lab)
  -- A: reach vs unarmed idle opponent, and vs armed opponent (same guard / other guard)
  for _, g0 in ipairs(GN) do
    lab.section("reach " .. g0)
    local lo, hi = nil, nil
    local line = {}
    for gap = 8, 64 do
      L.duel(gap, { pre0 = G[g0], s1 = false })
      local r = L.go(40, inp(G[g0], { 1 }), nil)
      line[#line + 1] = r.d1 and ("%d:%d"):format(gap, r.d1) or (gap .. ":-")
    end
    lab.note("vs unarmed idle, gap:deathtick  " .. table.concat(line, " "))
  end
  -- B: 3x3 height matrix vs armed idle opponent at several gaps
  for _, gap in ipairs({ 20, 30, 40 }) do
    lab.section("matrix gap " .. gap)
    for _, g0 in ipairs(GN) do
      for _, g1 in ipairs(GN) do
        L.duel(gap, { pre0 = G[g0], pre1 = G[g1] })
        local blk, ev1 = nil, 0
        local r = L.go(50, inp(G[g0], { 1 }), G[g1], { each = function(t, lab, r)
          if not blk and bit.band(L.u(0, 0x80), 8) ~= 0 then blk = t end
        end })
        lab.note(("atk %-4s def %-4s : def died %s, atk died %s, blocked tick %s | after 50: %s || %s"):format(
          g0, g1, tostring(r.d1), tostring(r.d0), tostring(blk), L.desc(0), L.desc(1)))
      end
    end
  end
end
