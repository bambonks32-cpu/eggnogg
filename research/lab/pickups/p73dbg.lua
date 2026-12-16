-- session 2, part B2: throw -> re-arm -> throw cycles (RELOAD), bot with parameters, spacing sweep
return function(lab)
  local C = lab.include("common")
  local F = C.F
  C.reset(lab)
  lab.place(0, { x = 548, sword = true, facing = 1 }); lab.place(1, { x = 1040, sword = true, facing = -1 })
  C.q(lab, 12)
  -- park P1 out of the way: in the air far right would fall; keep it armed at 1040 (throws are freed before reaching it)
  local S = lab.save()

  -- bot: method = "slide" | "duck"; trig = slide when next sword <= trig px ahead (feet to sword);
  -- route = "jump" | "run"; rdown = slide tick at which down is released (or the duck lock tick)
  local function cycle(spacing, nsw, method, trig, route, rdown, first_off, opts)
    opts = opts or {}
    lab.load(S)
    local x0 = lab.p(0).x
    local swx = {}
    for k = 1, nsw do swx[k] = x0 + (first_off or 40) + (k - 1) * spacing; C.lying(lab, swx[k]) end
    local rel, picks = {}, {}
    local phase, st, slt, pk = "throw", 0, 0, 0
    local nextk = 1
    local lastj = -5
    local prev = true
    local thrown = {}
    local function input(t)
      local p = lab.p(0)
      local s = C.sname(lab, 0)
      -- remove freshly thrown swords (they would land on the course)
      if phase == "throw" then
        if t == 1 then return "right" end
        return "right+attack"
      elseif phase == "go" then
        local sx = swx[nextk]
        if p.sword then
          if s == "run" or s == "jump" then phase = "throw"; return "right+attack" end
          if s == "duck" then
            slt = slt + 1
            local b = (method == "slide" or slt >= 2) and "right" or ""
            if slt <= rdown then b = b .. "+down" end
            if route == "jump" and slt == (opts.jt or (method == "slide" and 18 or 15)) then b = b .. "+jump" end
            return b
          end
          -- stance or anything else
          if route == "jump" and lastj ~= t - 1 then lastj = t; return "jump" end
          return "right"
        end
        if not sx then return "right" end
        local d = sx - p.x
        if s == "duck" then slt = slt + 1; return method == "slide" and "right+down" or "down" end
        if method == "slide" then
          if d <= trig and s == "run" then slt = 0; return "right+down+jump" end
          return "right"
        else
          if math.abs(d) <= trig and math.abs(p.vx) < 0.3 then slt = 0; return "down+jump" end
          if d > trig then return "right" end
          return ""
        end
      end
      return ""
    end
    local ok = lab.run(opts.n or 700, input, nil, { log = false, events = opts.ev, each = function(t, lab)
      local p = lab.p(0)
      if prev and not p.sword then rel[#rel + 1] = t; phase = "go"
        -- free the thrown sword(s) that are flying (not one of the course swords)
        for _, sw in ipairs(C.swords(lab)) do
          local r = C.sread(lab, sw.ptr)
          if math.abs(r.vx) > 0.5 or math.abs(r.vy) > 0.5 then lab.poke(sw.ptr, 0, "u8", 0) end
        end
      end
      if not prev and p.sword then picks[#picks + 1] = t; nextk = nextk + 1 end
      prev = p.sword
    end, stop = function(t, lab) return #rel >= nsw + 1 or lab.p(0).dead end })
    local gaps = {}
    for k = 2, #rel do gaps[#gaps + 1] = rel[k] - rel[k - 1] end
    return rel, picks, gaps
  end
  local function gstr(g) local s = {} for _, v in ipairs(g) do s[#s + 1] = tostring(v) end return table.concat(s, ",") end

  do for _,rt in ipairs({"run","jump"}) do local r,p,g = cycle(48, 2, "slide", 20, rt, 10, 40, {ev=true, n=200}); lab.note("rel "..gstr(r).." picks "..gstr(p)) end local r,p,g = cycle(48, 2, "duck", 4, "jump", 1, 40, {ev=true, n=300}); lab.note("rel "..gstr(r).." picks "..gstr(p)) return end
  local spacings = { 16, 24, 32, 48, 64, 96, 128 }
  for _, sp in ipairs(spacings) do
    local nsw = sp <= 64 and 4 or 3
    for _, method in ipairs({ "slide", "duck" }) do
      for _, route in ipairs({ "jump", "run" }) do
        local best, bestp
        local trigs = method == "slide" and lab.range(0, 60, 2) or { 2, 4, 6, 8, 10 }
        local rds = method == "slide" and { 2, 6, 10, 15, 20 } or { 1 }
        for _, trig in ipairs(trigs) do for _, rd in ipairs(rds) do
          local rel, picks, gaps = cycle(sp, nsw, method, trig, route, rd)
          if #gaps >= nsw then
            local steady = gaps[#gaps] -- last gap: steady state
            local tot = rel[#rel] - rel[1]
            if not best or tot < best.tot then best = { tot = tot, gaps = gstr(gaps), trig = trig, rd = rd } end
          end
        end end
        if best then
          lab.note(F("spacing %3d px, %d swords, %s+%s: releases 1->%d = %d ticks, gaps %s (trigger %d px, down released slide tick %d)", sp, nsw, method, route, nsw + 1, best.tot, best.gaps, best.trig, best.rd))
        else
          lab.note(F("spacing %3d px, %s+%s: no full cycle found", sp, method, route))
        end
      end
    end
  end
  -- the 16 px case of the throws report, with the first sword 16 px ahead of the start
  lab.section("design claim: 55 ticks")
  for _, route in ipairs({ "run", "jump" }) do
    for _, off in ipairs({ 16, 24, 32, 40, 56 }) do
      local best
      for trig = 0, 60, 2 do for _, rd in ipairs({ 2, 6, 10, 15 }) do
        local rel, picks, gaps = cycle(200, 1, "slide", trig, route, rd, off)
        if #gaps >= 1 and (not best or gaps[1] < best.g) then best = { g = gaps[1], trig = trig, rd = rd, pick = picks[1], r1 = rel[1] } end
      end end
      if best then lab.note(F("one spare sword %d px ahead of the start, slide+%s: release gap %d (release1 %d, pick %d, trigger %d)", off, route, best.g, best.r1, best.pick, best.trig)) end
    end
  end
end
