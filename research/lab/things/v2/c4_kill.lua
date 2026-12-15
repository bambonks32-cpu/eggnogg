-- c4: where a throw kills a standing target on the thrower's floor (and on ledges +16/+32/+48 px in open maps).
-- Map sky (open) or lanes (ceilings 1, 2, 3 tiles; floors y 32 / 80 / 144, thrower at x 560 next to the left wall).
-- Kill rule (b3): sword lethal (|v| >= 0.707), |sword.x - target.x| <= 6, h = feet_y - sword_y in [-6, +9].
local T, F
local AIMS = {
  { "N", function(P) return {} end },
  { "U1", function(P) return { {P + 14, P + 14, "up"} } end },
  { "U2", function(P) return { {P + 13, P + 14, "up"} } end },
  { "U3", function(P) return { {P + 12, P + 14, "up"} } end },
  { "U4", function(P) return { {P + 11, P + 14, "up"} } end },
  { "U", function(P) return { {P, P + 14, "up"} } end },
  { "D1", function(P) return { {P + 14, P + 14, "down"} } end },
  { "D2", function(P) return { {P + 13, P + 14, "down"} } end },
  { "D3", function(P) return { {P + 12, P + 14, "down"} } end },
  { "D4", function(P) return { {P + 11, P + 14, "down"} } end },
  { "D", function(P) return { {P, P + 14, "down"} } end },
}
local function ranges(set, step)
  local out, a, b = {}, nil, nil
  for d = 0, 600, step do
    if set[d] then if not a then a = d end; b = d
    elseif a then out[#out + 1] = (a == b) and tostring(a) or (a .. "-" .. b); a = nil end
  end
  if a then out[#out + 1] = (a == b) and tostring(a) or (a .. "-" .. b) end
  return #out > 0 and table.concat(out, ",") or "none"
end

return function(lab)
  T = lab.include("tl"); F = T.F
  local lanes = lab.solid(600, 40)
  local STATES = {
    { "stand", function(P) return { {P - 1, P + 40, "right"} } end, 12 },
    { "run40", function(P) return { {1, P + 40, "right"} } end, 41 },
    { "sjump2", function(P) return { {1, 1, "jump"} } end, 2 },
    { "sjump10", function(P) return { {1, 1, "jump"} } end, 10 },
    { "sjump18", function(P) return { {1, 1, "jump"} } end, 18 },
    { "rjump2", function(P) return { {1, P + 40, "right"}, {31, 31, "jump"} } end, 32 },
    { "rjump18", function(P) return { {1, P + 40, "right"}, {31, 31, "jump"} } end, 48 },
  }
  local LANES = lanes and { { "lane1(16px)", 0 }, { "lane2(32px)", 40 }, { "lane3(48px)", 88 } } or { { "open", 0 } }
  for li, ln in ipairs(LANES) do
    lab.section("K " .. ln[1])
    for _, st in ipairs(STATES) do
      for _, aim in ipairs(AIMS) do
        lab.reset()
        local other = lanes and ((li == 3) and 0 or 88) or 0
        if lanes then lab.place(1, { x = 1040, from_y = other, facing = 1, sword = true })
        else lab.place(1, { x = 536, from_y = 0, facing = -1, sword = true }) end
        lab.place(0, { x = lanes and 560 or 600, from_y = ln[2], facing = 1, sword = true })
        T.clear_swords(lab)
        lab.run(10, nil, nil, { log = false })
        local feet = lab.p(0).y
        local P = st[3]
        local segs = st[2](P)
        segs[#segs + 1] = { P, P + 20, "attack" }
        for _, s in ipairs(aim[2](P)) do segs[#segs + 1] = s end
        local w = T.watch(lab, 0)
        local px
        lab.run(P + 420, segs, nil, { log = false, each = function(t, lab)
          w.each(t, lab); if t == P then px = lab.p(0).x end
        end, stop = function(t) return w.gone or (w.trace[#w.trace] and w.trace[#w.trace].lie ~= 0) end })
        local tr = w.trace
        if #tr == 0 then
          lab.note(F("K %s %s %s: no throw (%s)", ln[1], st[1], aim[1], w.seqs()))
        else
          local kill = { [0] = {}, {}, {}, {} }
          local first = {}
          local bounces = {}
          local apex = -99
          for k = 1, #tr do
            local s = tr[k]
            local dx = s.x - px
            local h = feet - s.y
            if h > apex then apex = h end
            local lethal = (s.vx * s.vx + s.vy * s.vy) >= 0.5
            if lethal then
              for lv = 0, (lanes and 0 or 3) do
                local hh = h - 16 * lv
                if hh >= -6 and hh <= 9 then
                  for d = math.ceil((dx - 6) / 4) * 4, dx + 6, 4 do
                    if d >= 0 then
                      kill[lv][d] = true
                      if lv == 0 and d % 32 == 0 and not first[d] then first[d] = s.t - P end
                    end
                  end
                end
              end
            end
            if k > 1 and #bounces < 6 then
              local q = tr[k - 1]
              if q.vy < 0 and s.vy > 0.0 and math.abs(s.vy) < math.abs(q.vy) * 0.8 then bounces[#bounces + 1] = F("C%.0f", dx)
              elseif q.vy > 0 and s.vy <= 0 then bounces[#bounces + 1] = F("F%.0f", dx)
              elseif q.vx * s.vx < 0 then bounces[#bounces + 1] = F("W%.0f", dx) end
            end
          end
          local last = tr[#tr]
          local ft = {}
          for d = 32, 480, 32 do if first[d] then ft[#ft + 1] = d .. ":" .. first[d] end end
          lab.note(F("K %s %s %s | apex h %.0f | bounces %s | end dx %.0f%s", ln[1], st[1], aim[1], apex, table.concat(bounces, " "),
            last.x - px, w.gone and " (gone)" or ""))
          lab.note("   kills standing target at dx " .. ranges(kill[0], 4) .. (lanes and "" or (" | on +16: " .. ranges(kill[1], 4) ..
            " | +32: " .. ranges(kill[2], 4) .. " | +48: " .. ranges(kill[3], 4))))
          lab.note("   first lethal contact tick (from press) at dx " .. table.concat(ft, " "))
        end
      end
    end
  end
end
