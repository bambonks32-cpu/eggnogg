-- Map 4: greedy "dunk" route. From the current state, search right/left + jump (and double jump) timings for the
-- fastest next point; replay it, wait for player 0's respawn, repeat until the match ends (7 points).
return { map = 4, settle_ticks = 0, run = function(lab)
  local C = lab.include("common")
  local function sc() return lab.peek(0x55A314, 0, "i32") end
  local function guarded_run(n, pol, stop)
    local rng = lab.peek(0x496DA0, 0, "u32")
    return lab.run(n, function(t) lab.poke(0x496DA0, 0, "u32", rng) return pol(t) end, nil, { log = false,
      each = function() rng = lab.peek(0x496DA0, 0, "u32") end, stop = stop })
  end
  local function policy(dir, j1, d)
    return function(t)
      if t == j1 or (d and t == j1 + d) then return dir .. "+jump" end
      return dir end
  end
  C.start(lab, {})
  local T = 0
  local seq = {}
  local OPP = os.getenv and nil
  for point = 1, 7 do
    local blob = lab.save()
    local s0 = sc()
    local p = lab.p(0)
    local dir = p.x < 496 and "right" or "left"
    local best
    for j1 = 1, 90, 1 do
      for _, d in ipairs({ false, 6, 10, 14, 18, 22, 26 }) do
        lab.load(blob)
        local got
        guarded_run(best and (best.t - 1) or 260, policy(dir, j1, d), function(t)
          if sc() > s0 or lab.peek(0x542044, 0, "i32") ~= 0 then got = t return true end
        end)
        if got and (not best or got < best.t) then best = { t = got, j1 = j1, d = d } end
      end
    end
    lab.load(blob)
    if not best then lab.note(("POINT %d: no dunk found from x %.0f y %.0f (T %d)"):format(point, p.x, p.y, T)) break end
    guarded_run(best.t, policy(dir, best.j1, best.d))
    T = T + best.t
    seq[#seq + 1] = ("%s j%d%s pt@%d"):format(dir, best.j1, best.d and ("+" .. best.d) or "", T)
    lab.note(("POINT %d at T %d (from x %.0f y %.0f: %s jump at +%d%s) score %d end %d"):format(point, T, p.x, p.y, dir,
      best.j1, best.d and (" and +" .. (best.j1 + best.d)) or "", sc(), lab.peek(0x542044, 0, "i32")))
    if lab.peek(0x542044, 0, "i32") ~= 0 then lab.note("MATCH END at T " .. T) break end
    -- wait for the respawn (player 0 alive and not frozen)
    local w = guarded_run(400, function() return "" end, function() local q = lab.p(0) return q.state ~= 8 and q.state ~= 9 end)
    T = T + w
    local q = lab.p(0)
    lab.note(("  respawn at T %d x %.0f y %.0f sword %s p1 x %.0f st %d"):format(T, q.x, q.y, tostring(q.sword), lab.p(1).x, lab.p(1).state))
  end
  lab.note("DUNK seq " .. table.concat(seq, " | "))
end }
