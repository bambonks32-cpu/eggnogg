return function(lab)
  local C = lab.include("common")
  lab.section("T1 waveland: jump from full run; hold right+down from air tick D; press jump k ticks before landing (land at air tick 36)")
  for _, armed in ipairs({ false, true }) do
    for _, D in ipairs({ 1, 30 }) do
      local s = {}
      for _, k in ipairs({ -6, -4, -3, -2, -1, 0, 1, 2, 3, 4, 5, 6, 8, 9, 10, 12 }) do
        C.setup(lab, 545, 1, armed, 536)
        lab.run(90, "right", nil, { log = false })
        local sx = lab.p(0).x
        -- air tick numbering: t=1 is the jump press tick; landing happens at t=37 (grounded)
        local press = 37 - k
        local tr = C.trace(lab, 100, function(t)
          local b = "right"
          if t == 1 then return "right+jump" end
          if t >= D + 1 then b = b .. "+down" end
          if t == press then b = b .. "+jump" end
          return b
        end)
        local st, v = -1, 0
        for t = 1, #tr do if tr[t].st == "duck" then st = t; v = tr[t].vx; break end end
        local kind = st > 0 and (tr[st].aux == 1 and "slide" or "duck") or "none"
        s[#s + 1] = ("k%d:%s@%d(v%.2f) d100=%.0f"):format(k, kind, st, v, tr[100].x - sx)
      end
      lab.note(("waveland armed=%s down_from_air_tick=%d  %s"):format(tostring(armed), D, table.concat(s, " ")))
    end
    -- reference: no slide, keep running after landing
    C.setup(lab, 545, 1, armed, 536)
    lab.run(90, "right", nil, { log = false })
    local sx = lab.p(0).x
    local tr = C.trace(lab, 100, { {1, 1, "right+jump"}, {2, 100, "right"} })
    lab.note(("waveland ref armed=%s jump+run d100=%.0f; plain run d100=%.0f"):format(tostring(armed), tr[100].x - sx, (armed and 2.1 or 2.52) * 100))
  end
  lab.section("T2 turnaround from full run right")
  for _, armed in ipairs({ false, true }) do
    local plans = {
      reverse = function(t) return "left" end,
      release1_reverse = function(t) return t <= 1 and nil or "left" end,
      release3_reverse = function(t) return t <= 3 and nil or "left" end,
      jump_reverse = function(t) return t == 1 and "left+jump" or "left" end,
      stab_reverse = function(t) return t == 1 and "left+attack" or "left" end,
      attack_release_then_left = function(t) return t == 1 and "attack" or "left" end,
      slide_reverse = function(t) if t == 1 then return "right+down+jump" end if t <= 16 then return "left+down" end return "left" end,
      leftright_both = function(t) return "left+right" end,
    }
    for _, nm in ipairs({ "reverse", "release1_reverse", "release3_reverse", "jump_reverse", "stab_reverse", "attack_release_then_left", "slide_reverse", "leftright_both" }) do
      C.setup(lab, 700, 1, armed, 1045)
      lab.run(90, "right", nil, { log = false })
      local sx = lab.p(0).x
      local tr = C.trace(lab, 150, plans[nm])
      local t1, t2, tb, tface, maxx = -1, -1, -1, -1, 0
      for t = 1, #tr do
        if tface < 0 and tr[t].f == -1 then tface = t end
        if t1 < 0 and tr[t].vx <= -1.0 then t1 = t end
        if t2 < 0 and tr[t].vx <= -(armed and 2.0 or 2.4) then t2 = t end
        if tr[t].x - sx > maxx then maxx = tr[t].x - sx end
        if tb < 0 and t > 2 and tr[t].x <= sx then tb = t end
      end
      lab.note(("turn armed=%s %s: face_flip=%d vx<=-1 @%d vx<=-%.1f @%d overshoot=%.1f back_at_start=%d x150=%.0f states=%s"):format(tostring(armed), nm, tface, t1, armed and 2.0 or 2.4, t2, maxx, tb, tr[150].x - sx, C.states(tr)))
    end
  end
  lab.section("T3 room border pinning (non-leader)")
  for _, armed in ipairs({ false, true }) do
    C.setup(lab, 900, 1, armed, 600)
    local tr = C.trace(lab, 120, "right")
    lab.note(("border armed=%s x@120=%.2f vx@60..64=%s vx@120=%.3f states=%s"):format(tostring(armed), tr[120].x, C.strace(tr, 60, 64), tr[120].vx, C.states(tr)))
    -- pinned then slide
    local tr2 = C.trace(lab, 60, { {1, 1, "right+down+jump"}, {2, 60, "right+down"} })
    lab.note(("border slide armed=%s states=%s vx: %s"):format(tostring(armed), C.states(tr2), C.strace(tr2, 1, 20)))
    -- pinned, then turn left: is stored vx a problem
    C.setup(lab, 900, 1, armed, 600)
    lab.run(120, "right", nil, { log = false })
    local tr3 = C.trace(lab, 30, "left")
    lab.note(("border turn armed=%s vx: %s x: %s"):format(tostring(armed), C.strace(tr3, 1, 15), C.strace(tr3, 1, 15, "x")))
    -- pinned then release (stance glide while pinned)
    C.setup(lab, 900, 1, armed, 600)
    lab.run(120, "right", nil, { log = false })
    local tr4 = C.trace(lab, 30, nil)
    lab.note(("border release armed=%s vx: %s"):format(tostring(armed), C.strace(tr4, 1, 12)))
    -- pinned then jump: vx in air
    C.setup(lab, 900, 1, armed, 600)
    lab.run(120, "right", nil, { log = false })
    local tr5 = C.trace(lab, 40, { {1, 1, "jump"} })
    lab.note(("border jump armed=%s vx: %s x: %s"):format(tostring(armed), C.strace(tr5, 1, 10), C.strace(tr5, 1, 10, "x")))
  end
  lab.section("T4 end of attacks -> run: speed in the ticks after (dir held)")
  for _, armed in ipairs({ false, true }) do
    C.setup(lab, 600, 1, armed, 1045)
    lab.run(90, "right", nil, { log = false })
    local sx = lab.p(0).x
    local tr = C.trace(lab, 80, { {1, 80, "right"}, {1, 1, "attack"} })
    lab.note(("attack_end armed=%s states=%s vx: %s"):format(tostring(armed), C.states(tr), C.strace(tr, 1, 60)))
  end
end
