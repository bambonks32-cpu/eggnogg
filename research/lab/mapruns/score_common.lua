-- Map 4 greedy point search. From the current state try: direction d (toward the pool), jump at j1 (optional second
-- jump at j1+dd), throw press at j1+e (right/left+attack, attack held to wind-up tick 15, aim on the last a ticks).
-- Keep the candidate with the earliest point; replay it; if player 0 is dead, wait for the respawn; repeat to 7.
return function(lab, mode)
  local C = lab.include("common")
  local function sc() return lab.peek(0x55A314, 0, "i32") end
  local function far()
    lab.poke(1, 0x78, "u8", 8); lab.poke(1, 0x18, "i32", 100); lab.poke(1, 0x0D, "u8", 0)
    lab.poke(1, 0x24, "f32", 20); lab.poke(1, 0x2C, "f32", 20); lab.poke(1, 0x28, "f32", 400); lab.poke(1, 0x30, "f32", 400)
    lab.poke(1, 0x34, "f32", 0); lab.poke(1, 0x38, "f32", 0); lab.poke(1, 0x12, "u8", 1)
  end
  local opp = mode == "parked" and function() far() return "" end or nil
  local function grun(n, pol, stop)
    local rng = lab.peek(0x496DA0, 0, "u32")
    return lab.run(n, function(t) lab.poke(0x496DA0, 0, "u32", rng) return pol(t) end, opp, { log = false,
      each = function() rng = lab.peek(0x496DA0, 0, "u32") end, stop = stop })
  end
  local AIMS = { { "N", "", 0 } }
  for a = 1, 5 do AIMS[#AIMS + 1] = { "U" .. a, "+up", a }; AIMS[#AIMS + 1] = { "D" .. a, "+down", a } end
  local function pol(dir, j1, dd, e, A)
    return function(t)
      local b = dir
      if j1 and (t == j1 or (dd and t == j1 + dd)) then b = b .. "+jump" end
      if e then
        local k = t - (j1 or 0) - e
        if k == 0 then b = dir .. "+attack" elseif k > 0 and k <= 14 then b = dir .. "+attack" .. ((k > 14 - A[3]) and A[2] or "") end
      end
      return b
    end
  end
  C.start(lab, { cpu = mode == "cpu" })
  if mode == "parked" then lab.kill(1); far() end
  local T, seq = 0, {}
  -- re-arm: fastest way to be alive and armed again (walk/jump into a hazard and respawn, or duck/slide onto a
  -- loose sword). Candidates: dir, jump at j1 (+dd), duck from s for 12 ticks, slide at s.
  local function rearm()
    local blob = lab.save()
    local best
    for _, dir in ipairs({ "right", "left", "" }) do
      for j1 = 0, 60, 4 do
        for _, dd in ipairs({ false, 10, 20 }) do
          for _, act in ipairs({ "none", "duck", "slide" }) do
            for s = 0, (act == "none" and 0 or 60), 6 do
              if not (j1 == 0 and dd) then
                lab.load(blob)
                local got
                grun(best and (best.t - 1) or 420, function(t)
                  if act == "duck" and t >= s and t < s + 12 then return "down" end
                  if act == "slide" and t == s then return dir .. "+down+jump" end
                  if act == "slide" and t > s and t < s + 15 then return dir .. "+down" end
                  if j1 > 0 and (t == j1 or (dd and t == j1 + dd)) then return dir .. "+jump" end
                  return dir end, function(t)
                    local q = lab.p(0)
                    if q.sword and q.state ~= 8 and q.state ~= 9 then got = t return true end end)
                if got and (not best or got < best.t) then best = { t = got, desc = ("%s j%d%s %s@%d"):format(dir == "" and "stand" or dir, j1, dd and ("+" .. dd) or "", act, s),
                  f = { dir, j1, dd, act, s } } end
              end
            end
          end
        end
      end
    end
    lab.load(blob)
    if not best then return nil end
    local dir, j1, dd, act, s = best.f[1], best.f[2], best.f[3], best.f[4], best.f[5]
    grun(best.t, function(t)
      if act == "duck" and t >= s and t < s + 12 then return "down" end
      if act == "slide" and t == s then return dir .. "+down+jump" end
      if act == "slide" and t > s and t < s + 15 then return dir .. "+down" end
      if j1 > 0 and (t == j1 or (dd and t == j1 + dd)) then return dir .. "+jump" end
      return dir end)
    return best
  end
  local killed_once = false
  local point = 0
  while point < 7 do
    point = point + 1
    ::again::
    if not lab.p(0).sword and lab.p(0).state ~= 8 then
      local r = rearm()
      if not r then lab.note(("REARM failed at T %d"):format(T)) break end
      T = T + r.t
      seq[#seq + 1] = ("rearm %s -> %d"):format(r.desc, T)
      local q = lab.p(0)
      lab.note(("REARM at T %d: %s; now x %.0f y %.0f"):format(T, r.desc, q.x, q.y))
    end
    local blob = lab.save()
    local s0 = sc()
    local p = lab.p(0)
    local best
    local H = 220
    for _, dir in ipairs({ "right", "left" }) do
      for j1 = 0, 60, 3 do
        for _, dd in ipairs({ false, 10, 18, 26 }) do
          if not (j1 == 0 and dd) then
            for _, e in ipairs({ false, 4, 8, 12, 16, 20 }) do
              for ai, A in ipairs(AIMS) do
                if e or ai == 1 then
                  lab.load(blob)
                  local got
                  grun(best and (best.t - 1) or H, pol(dir, j1 > 0 and j1 or nil, dd, e, A), function(t)
                    if sc() > s0 then got = t return true end
                    if lab.p(0).state == 8 and sc() == s0 and t > 60 then return true end end)
                  if got and (not best or got < best.t) then best = { t = got, dir = dir, j1 = j1, dd = dd, e = e, A = A } end
                end
              end
            end
          end
        end
      end
    end
    lab.load(blob)
    if not best and lab.p(1).state ~= 8 and not killed_once then
      -- no point reachable: kill player 1 first (same candidate family, objective = player 1 dead, player 0 alive)
      killed_once = true
      local kb
      for _, dir in ipairs({ "right", "left" }) do
        for j1 = 0, 60, 3 do
          for _, dd in ipairs({ false, 10, 18 }) do
            for _, e in ipairs({ false, 1, 2, 4, 8, 12, 16 }) do
              for ai, A in ipairs(AIMS) do
                if (e or ai == 1) and not (j1 == 0 and dd) then
                  lab.load(blob)
                  local got
                  grun(kb and (kb.t - 1) or 200, pol(dir, j1 > 0 and j1 or nil, dd, e, A), function(t)
                    if lab.p(0).state == 8 then return true end
                    if lab.p(1).state == 8 then got = t return true end end)
                  if got and (not kb or got < kb.t) then kb = { t = got, dir = dir, j1 = j1, dd = dd, e = e, A = A } end
                end
              end
            end
          end
        end
      end
      lab.load(blob)
      if kb then
        grun(kb.t, pol(kb.dir, kb.j1 > 0 and kb.j1 or nil, kb.dd, kb.e, kb.A))
        T = T + kb.t
        local desc = ("%s%s%s%s"):format(kb.dir, kb.j1 > 0 and (" jump+" .. kb.j1) or "", kb.dd and (" jump+" .. (kb.j1 + kb.dd)) or "",
          kb.e and (" attack+" .. (kb.j1 + kb.e) .. " " .. kb.A[1]) or "")
        seq[#seq + 1] = "kill " .. desc .. " -> " .. T
        lab.note(("KILL p1 at T %d: %s; p0 sword %s"):format(T, desc, tostring(lab.p(0).sword)))
        goto again
      end
    end
    if not best then lab.note(("POINT %d: none within %d ticks from x %.0f y %.0f sword %s (T %d)"):format(point, H, p.x, p.y, tostring(p.sword), T)) break end
    grun(best.t, pol(best.dir, best.j1 > 0 and best.j1 or nil, best.dd, best.e, best.A))
    T = T + best.t
    local desc = ("%s%s%s%s"):format(best.dir, best.j1 > 0 and (" jump+" .. best.j1) or "", best.dd and (" jump+" .. (best.j1 + best.dd)) or "",
      best.e and (" throw+" .. (best.j1 + best.e) .. " " .. best.A[1]) or "")
    seq[#seq + 1] = desc .. " -> " .. T
    lab.note(("POINT %d at T %d: from x %.0f y %.0f sword %s: %s; p0 st %d; end %d"):format(point, T, p.x, p.y, tostring(p.sword), desc,
      lab.p(0).state, lab.peek(0x542044, 0, "i32")))
    if lab.peek(0x542044, 0, "i32") ~= 0 then lab.note(("SCORE %s END at T %d"):format(mode, T)) break end
    if lab.p(0).state == 8 or lab.p(0).state == 9 then
      local w = grun(400, function() return "" end, function() local q = lab.p(0) return q.state ~= 8 and q.state ~= 9 end)
      T = T + w
      local q = lab.p(0)
      lab.note(("  respawn at T %d x %.0f y %.0f sword %s"):format(T, q.x, q.y, tostring(q.sword)))
    end
  end
  lab.note(("SCORESEQ %s | %s"):format(mode, table.concat(seq, " | ")))
end
