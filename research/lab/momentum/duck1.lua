return function(lab)
  local C = lab.include("common")
  lab.section("D1 duck from stance: down at 1, jump at j")
  for _, armed in ipairs({ false, true }) do
    local s = {}
    for _, j in ipairs({ 1, 2, 3, 5, 10 }) do
      C.setup(lab, 700, 1, armed, 1045)
      local tr = C.trace(lab, 40, { {1, 40, "down"}, {j, j, "jump"} })
      s[#s + 1] = ("j%d:%s"):format(j, C.states(tr))
    end
    lab.note(("duck_entry armed=%s %s"):format(tostring(armed), table.concat(s, " | ")))
    -- stance timer: after landing/after other state. Duck right after a stab ends
  end
  lab.section("D2 duck exit: release down at r, or jump at r")
  for _, armed in ipairs({ false, true }) do
    local s = {}
    for _, r in ipairs({ 2, 5, 10, 14, 15, 16, 17, 20, 30 }) do
      C.setup(lab, 700, 1, armed, 1045)
      local tr = C.trace(lab, 50, { {1, r, "down"}, {1, 1, "jump"} })
      s[#s + 1] = ("rel%d:%s"):format(r, C.states(tr))
    end
    lab.note(("duck_exit_release armed=%s %s"):format(tostring(armed), table.concat(s, " | ")))
    s = {}
    for _, r in ipairs({ 5, 10, 15, 16, 17, 20, 30 }) do
      C.setup(lab, 700, 1, armed, 1045)
      local tr = C.trace(lab, 50, { {1, 50, "down"}, {1, 1, "jump"}, {r, r, "jump"} })
      s[#s + 1] = ("jump%d:%s"):format(r, C.states(tr))
    end
    lab.note(("duck_exit_jump armed=%s %s"):format(tostring(armed), table.concat(s, " | ")))
    -- release down and press right at the same tick: how fast does running start
    s = {}
    for _, r in ipairs({ 16, 20 }) do
      C.setup(lab, 700, 1, armed, 1045)
      local tr = C.trace(lab, 50, { {1, r, "down"}, {1, 1, "jump"}, {r + 1, 50, "right"} })
      s[#s + 1] = ("rel%d+right:%s vx(r+1..r+8)=%s"):format(r, C.states(tr), C.strace(tr, r + 1, r + 8))
    end
    lab.note(("duck_exit_run armed=%s %s"):format(tostring(armed), table.concat(s, " | ")))
  end
  lab.section("D3 duck walk / crawl speed and turning")
  for _, armed in ipairs({ false, true }) do
    for _, plan in ipairs({ "right", "left", "right_then_left" }) do
      C.setup(lab, 700, 1, armed, 1045)
      local inp = { {1, 120, "down"}, {1, 1, "jump"} }
      if plan == "right" then inp[3] = { 1, 120, "right" } elseif plan == "left" then inp[3] = { 1, 120, "left" }
      else inp[3] = { 1, 60, "right" }; inp[4] = { 61, 120, "left" } end
      local tr = C.trace(lab, 120, inp)
      local f = {}
      for _, t in ipairs({ 1, 10, 15, 16, 17, 20, 60, 61, 62, 63, 70, 120 }) do f[#f + 1] = ("%d:x%.2f f%d sp%d"):format(t, tr[t].x, tr[t].f, tr[t].sp) end
      lab.note(("duckwalk armed=%s %s states=%s | %s"):format(tostring(armed), plan, C.states(tr), table.concat(f, " ")))
    end
  end
  lab.section("D4 ducking as a brake: run k ticks then down+jump (|vx|<=1 gives duck), compare stop distance")
  for _, armed in ipairs({ false, true }) do
    for _, k in ipairs({ 3, 4, 5, 6, 90 }) do
      for _, how in ipairs({ "duck", "release", "reverse", "slide_then_jump" }) do
        C.setup(lab, 600, 1, armed, 1045)
        lab.run(k, "right", nil, { log = false })
        local sx, v0 = lab.p(0).x, lab.p(0).vx
        local inp
        if how == "duck" then inp = { {1, 80, "down"}, {1, 1, "jump"} }
        elseif how == "release" then inp = nil
        elseif how == "reverse" then inp = function(t, lab) return lab.p(0).vx > 0 and "left" or nil end
        else inp = { {1, 80, "down"}, {1, 1, "jump"}, {16, 16, "jump"} } end
        local tr = C.trace(lab, 80, inp)
        local stop = -1 for t = 1, #tr do if math.abs(tr[t].vx) < 0.05 then stop = t break end end
        lab.note(("brake armed=%s k=%d v0=%.2f %s: t(|v|<0.05)=%d dist=%.2f states=%s"):format(tostring(armed), k, v0, how, stop, (stop > 0 and tr[stop].x or tr[80].x) - sx, C.states(tr)))
      end
    end
  end
  lab.section("D5 crawl after slide: speed, direction, facing, pass-through")
  for _, armed in ipairs({ false, true }) do
    C.setup(lab, 545, 1, armed, 1045)
    lab.run(90, "right", nil, { log = false })
    local tr = C.trace(lab, 200, { {1, 200, "down"}, {1, 1, "jump"}, {1, 120, "right"}, {121, 200, "left"} })
    local f = {}
    for _, t in ipairs({ 60, 66, 67, 68, 70, 100, 120, 121, 122, 123, 130, 200 }) do f[#f + 1] = ("%d:x%.2f vx%.3f f%d sp%d a%d"):format(t, tr[t].x, tr[t].vx, tr[t].f, tr[t].sp, tr[t].aux) end
    lab.note(("crawl armed=%s states=%s | %s"):format(tostring(armed), C.states(tr), table.concat(f, " ")))
  end
end
