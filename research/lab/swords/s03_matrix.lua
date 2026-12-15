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
local function outcome(r, blk)
  if r.d0 and r.d1 then return "TRADE" .. r.d0 .. "/" .. r.d1 end
  if r.d1 then return "K" .. r.d1 end
  if r.d0 then return "X" .. r.d0 end
  if blk then return "b" .. blk end
  return "."
end
return function(lab)
  L.setup(lab)
  lab.section("fine matrix: gap -> outcome (K<t> defender died at t, b<t> blocked at t, X attacker died)")
  for _, g0 in ipairs(GN) do
    for _, g1 in ipairs(GN) do
      local line = {}
      for gap = 10, 44 do
        L.duel(gap, { pre0 = G[g0], pre1 = G[g1] })
        local blk
        local r = L.go(45, inp(G[g0], { 1 }), G[g1], { each = function(t)
          if not blk and bit.band(L.u(0, 0x80), 8) ~= 0 then blk = t end
        end })
        line[#line + 1] = gap .. "=" .. outcome(r, blk)
      end
      lab.note(("atk %-4s def %-4s: %s"):format(g0, g1, table.concat(line, " ")))
    end
  end
  lab.section("trace gap 20 atk mid def up")
  L.duel(20, { pre1 = "up" })
  local r = L.go(36, inp(nil, { 1 }), "up", { trace = true }); L.dump(r)
  lab.section("trace gap 20 atk mid def mid")
  L.duel(20)
  r = L.go(36, inp(nil, { 1 }), nil, { trace = true }); L.dump(r)
  lab.section("block tolerance: defender guard angle forced (attacker neutral, gap 30)")
  for _, v in ipairs({ 0, 8, 16, 24, 28, 30, 31, 32, 33, 34, 36, 40, -30, -32, -33, -34, -40 }) do
    L.duel(30)
    lab.poke(1, 0xc0, "f32", v / 0.9)
    local blk
    r = L.go(30, inp(nil, { 1 }), nil, { each = function(t)
      lab.poke(1, 0xc0, "f32", v / 0.9)
      if not blk and bit.band(L.u(0, 0x80), 8) ~= 0 then blk = t end
    end })
    lab.note(("def c0=%5.1f -> %s"):format(v, outcome(r, blk)))
  end
  lab.section("stab vs stab: p0 attacks t=10, p1 attacks t=10+k")
  for _, gap in ipairs({ 24, 30, 36, 40, 44, 50 }) do
    for _, hh in ipairs({ { "mid", "mid" }, { "up", "mid" }, { "mid", "down" } }) do
      local line = {}
      for k = -8, 8 do
        L.duel(gap, { pre0 = G[hh[1]], pre1 = G[hh[2]] })
        local r = L.go(60, inp(G[hh[1]], { 10 }), inp(G[hh[2]], { 10 + k }))
        local s = (r.d0 and ("0d" .. r.d0) or "") .. (r.d1 and ("1d" .. r.d1) or "")
        line[#line + 1] = ("%+d:%s"):format(k, s == "" and "-" or s)
      end
      lab.note(("gap %d p0 %s p1 %s | %s"):format(gap, hh[1], hh[2], table.concat(line, " ")))
    end
  end
end
