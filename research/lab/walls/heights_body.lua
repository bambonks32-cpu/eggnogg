-- brute force: greatest feet height with N = 1, 2, 3 wall jumps
local B = {}
function B.run(lab, configs)
  local C = lab.include("common")
  local FL = C.FLOOR - 0.15
  local function trial(cfg, ks, N)
    C.setup(lab, cfg.x, { draw = cfg.draw, sword = cfg.sword, settle = 2 })
    local cnt = 0
    local r = C.climb(lab, { ks = ks, hold = cfg.hold, dir = cfg.dir, n = 200,
      stop = function(t, lab)
        local p = lab.p(0)
        if t > 3 and p.grounded then return true end
        local wj = lab.peek(0, 0x90, "u8")
        if wj >= N and p.vy > 0.2 then return true end
        if wj >= 3 and p.vy > 0.2 then return true end
        return false
      end })
    return r
  end
  for _, cfg in ipairs(configs) do
    lab.section("heights " .. cfg.name)
    -- N = 1
    local best1 = { a = -1 }
    for k1 = 6, 50 do
      local r = trial(cfg, { k1 }, 1)
      if r.wj >= 1 and r.apex > best1.a then best1 = { a = r.apex, k = { k1 }, t = r.tapex } end
    end
    lab.note(("%s N=1 best apex %.2f px (%.2f tiles) ks=%s tapex=%d"):format(cfg.name, best1.a, best1.a / 16,
      best1.k and table.concat(best1.k, ",") or "-", best1.t or 0))
    -- N = 2
    local best2, pairs = { a = -1 }, {}
    local S2 = cfg.step2 or 1
    for k1 = 6, 36, S2 do
      for k2 = 1, 45, S2 do
        local r = trial(cfg, { k1, k2 }, 2)
        if r.wj >= 2 then
          pairs[#pairs + 1] = { k1, k2, r.apex }
          if r.apex > best2.a then best2 = { a = r.apex, k = { k1, k2 }, t = r.tapex } end
        end
      end
    end
    if best2.k and S2 > 1 then
      local b = best2.k
      for k1 = math.max(6, b[1] - S2), b[1] + S2 do
        for k2 = math.max(1, b[2] - S2), b[2] + S2 do
          local r = trial(cfg, { k1, k2 }, 2)
          if r.wj >= 2 and r.apex > best2.a then best2 = { a = r.apex, k = { k1, k2 }, t = r.tapex } end
        end
      end
    end
    lab.note(("%s N=2 best apex %.2f px (%.2f tiles) ks=%s tapex=%d (%d working pairs)"):format(cfg.name, best2.a, best2.a / 16,
      best2.k and table.concat(best2.k, ",") or "-", best2.t or 0, #pairs))
    -- N = 3 : coarse grid
    local best3 = { a = -1 }
    local n3 = 0
    local S3 = cfg.step3 or 2
    for k1 = 6, 36, S3 do
      for k2 = 1, 45, S3 do
        for k3 = 1, 45, S3 do
          local r = trial(cfg, { k1, k2, k3 }, 3)
          if r.wj >= 3 then
            n3 = n3 + 1
            if r.apex > best3.a then best3 = { a = r.apex, k = { k1, k2, k3 }, t = r.tapex } end
          end
        end
      end
    end
    -- refine around the best
    if best3.k then
      local b = best3.k
      local R = math.max(2, S3 - 1)
      for k1 = math.max(6, b[1] - R), b[1] + R do
        for k2 = math.max(1, b[2] - R), b[2] + R do
          for k3 = math.max(1, b[3] - R), b[3] + R do
            local r = trial(cfg, { k1, k2, k3 }, 3)
            if r.wj >= 3 and r.apex > best3.a then best3 = { a = r.apex, k = { k1, k2, k3 }, t = r.tapex } end
          end
        end
      end
    end
    lab.note(("%s N=3 best apex %.2f px (%.2f tiles) ks=%s tapex=%d (%d working triples, coarse)"):format(cfg.name, best3.a, best3.a / 16,
      best3.k and table.concat(best3.k, ",") or "-", best3.t or 0, n3))
    -- replay best of each N with wall-jump ticks
    for N, b in ipairs({ best1, best2, best3 }) do
      if b.k then
        local r = trial(cfg, b.k, 9)
        local parts = {}
        for i, t in ipairs(r.wjt) do parts[#parts + 1] = ("t%d y%.1f x%.1f"):format(t, FL - r.rec[t].y, r.rec[t].x) end
        lab.note(("  replay N=%d: apex %.2f at t%d, wj at [%s]"):format(N, r.apex, r.tapex, table.concat(parts, "; ")))
      end
    end
  end
end
return B
