-- a04: jump-ins. p0 jumps toward p1 (standing jump holding toward, or running jump), attack tapped at jump tick k
-- (or none, or held for a throw). p1 holds a state. Table rows = gap at jump time, cols = attack tick.
-- codes: K p1 dies, X p0 dies, T both same tick, k/x both (who first), digit = HP lost by p1 /12.5, - p0 lost HP,
-- S p1 squashed (head bounce), s p0 squashed, b block, . nothing
return function(lab)
  local C = lab.include("common"); C.setup(lab)
  local A = lab.include("common2"); A.setup(lab, C)
  local KS = { "no", 1, 3, 5, 7, 9, 11, 13, 15, 17, 19, 21, 23, 25, 27, 29, 31, 33, 35 }
  local GAPS = lab.range(14, 86, 6)
  local MODES = { { "stand", 0 }, { "run", 14 } }
  local DEFS = { "mid", "hi", "lo", "duck", "una" }
  local HOLD = 1
  local noted = {}
  local landed
  for _, md in ipairs(MODES) do
    for _, arm in ipairs({ true, false }) do
      for _, dk in ipairs(DEFS) do
        local pre1, in1 = A.def(dk)
        lab.table(("%s jump, p0 %s vs p1 %s (cols: attack tick after jump; no = no attack)"):format(md[1], arm and "ARMED" or "UNARMED", dk),
          GAPS, KS, function(gap, k)
            lab.reset()
            local runup = md[2]
            -- with a run-up the gap at jump time is gap; start further back by the distance run
            local back = (runup > 0) and (arm and 20.5 or 23.5) or 0
            lab.place(0, { x = 700 - back, facing = 1, sword = arm })
            lab.place(1, { x = 700 + gap, facing = -1, sword = dk ~= "una" })
            lab.run(30, nil, pre1, { log = false })
            local J = runup + 1
            landed = nil
            local function i0(t)
              local s = (t <= J + 1 or not lab.p(0).grounded) and not landed and "right" or ""
              if t > J + 1 and lab.p(0).grounded then landed = landed or t end
              if t == J then s = s .. "+jump"
                local key = md[1] .. tostring(arm)
                if not noted[key] then noted[key] = true
                  lab.note(("calib %s armed=%s: gap at jump tick = %.2f (nominal %d), vx0 = %.2f"):format(md[1], tostring(arm), lab.p(1).x - lab.p(0).x, gap, lab.p(0).vx)) end
              end
              if k ~= "no" and t >= J + k and t < J + k + HOLD then s = s .. "+attack" end
              return s
            end
            local c, info = A.trial(J + 75, i0, in1, { stop = function(t) return landed and t > landed + 15 end })
            local dt = info.d1 or info.d0 or info.th1 or info.sq1
            if dt and landed and dt > landed then c = c .. "'" end
            return c
          end, { corner = "gap" })
      end
    end
  end
end
