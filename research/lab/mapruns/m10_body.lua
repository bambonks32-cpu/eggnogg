-- Encounter table (ENV=flat): P0 runs right at full speed from x 580; P1 stands at x 780 facing left (idle armed mid
-- guard, or CPU). P0 does one action when the gap (P1.x - P0.x) first drops to s. Result: tick P0 reaches x 900 alive
-- (free run reference printed), K = P1 killed, D = P0 died, B = blocked (not there by tick 200).
return function(lab)
  local C = lab.include("common")
  local acts = {
    slide = { { 0, "right+down+jump" }, { 1, 14, "right+down" } },
    slidec = { { 0, "right+down+jump" }, { 1, 14, "right+down" }, { 15, 15, "right+jump" } },
    jump = { { 0, "right+jump" } },
    flecheu = { { 0, 5, "right+up" }, { 6, "right+up+attack" }, { 7, 16, "right+up" } },
    fleched = { { 0, 5, "right+down" }, { 6, "right+down+attack" }, { 7, 16, "right+down" } },
    fleche = { { 0, "right+attack" } },
    throw = { { 0, 17, "right+attack" } },
    glideu = { { 0, "up+attack" }, { 1, 8, "up" } },
    jumpatk = { { 0, "right+jump" }, { 8, "right+attack" } },
  }
  local order = { "slide", "slidec", "jump", "flecheu", "fleched", "fleche", "throw", "glideu", "jumpatk" }
  local function trial(armed, cpu, act, s, frozen)
    C.start(lab, { cpu = cpu })
    lab.place(0, { x = 580, vx = armed and 2.1 or 2.52, facing = 1, sword = armed })
    lab.place(1, { x = 780, facing = -1, sword = true })
    if frozen then lab.poke(1, 0x0D, "u8", frozen); lab.poke(1, 0x7C, "u8", 15) end
    local fire, res, kill, died
    local segs = act and acts[act] or {}
    local T = lab.run(200, function(t)
      local p, q = lab.p(0), lab.p(1)
      if act and not fire and q.x - p.x <= s then fire = t end
      if fire then
        local r = t - fire
        for _, g in ipairs(segs) do
          local a, b, bt = g[1], g[3] and g[2] or g[1], g[3] or g[2]
          if r >= a and r <= b then return bt end
        end
      end
      return "right"
    end, nil, { log = false, stop = function(t)
      if not kill and lab.p(1).state == 8 then kill = t end
      if lab.p(0).state == 8 then died = t return true end
      if lab.p(0).x >= 900 then res = t return true end
    end })
    if died then return "D" .. (kill and "k" or "") end
    if res then return res .. (kill and "K" or "") end
    return "B" .. (kill and "K" or "")
  end
  for _, cfg in ipairs({ { true, false, "armed vs idle" }, { false, false, "unarmed vs idle" }, { true, true, "armed vs CPU" }, { false, true, "unarmed vs CPU" } }) do
    local armed, cpu = cfg[1], cfg[2]
    -- free reference: P1 far away (behind P0)
    C.start(lab, { cpu = cpu }); lab.place(0, { x = 580, vx = armed and 2.1 or 2.52, sword = armed, facing = 1 }); lab.place(1, { x = 540, facing = 1 })
    local ref = lab.run(200, "right", nil, { log = false, stop = function() return lab.p(0).x >= 900 end })
    lab.note(("ENC %s: free run 580->900 in %d ticks"):format(cfg[3], ref))
    local svals = lab.range(8, 120, 4)
    lab.table("ENC " .. cfg[3] .. " (row = action, col = gap s at the press)", order, svals, function(a, s) return trial(armed, cpu, a, s) end, { corner = "act\\s" })
  end
end
