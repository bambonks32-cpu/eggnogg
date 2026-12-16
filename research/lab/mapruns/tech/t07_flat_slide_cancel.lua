-- ENV=flat
-- Flat room: armed runner from x 580 at full speed, idle armed opponent standing at x 780 facing it. Slide
-- (right+down+jump, then right+down 14 ticks) when the gap first drops to 24 px, then right+jump (cancel) and run.
-- The runner passes under the guard and reaches x 900 alive at tick 158-161 (free run 154).
return { map = 5, settle_ticks = 0, run = function(lab)
  local C = lab.include("common"); local D = lab.include("demo")
  C.start(lab, {})
  lab.place(0, { x = 580, vx = 2.1, facing = 1, sword = true })
  lab.place(1, { x = 780, facing = -1, sword = true })
  local fire, res, died
  lab.run(220, function(t)
    local p, q = lab.p(0), lab.p(1)
    if not fire and q.x - p.x <= 24 then fire = t end
    if fire then
      local r = t - fire
      if r == 0 then return "right+down+jump" end
      if r <= 14 then return "right+down" end
      if r == 15 then return "right+jump" end
    end
    return "right"
  end, nil, { log = false, stop = function(t)
    if lab.p(0).state == 8 then died = t return true end
    if lab.p(0).x >= 900 then res = t return true end end })
  D.result(lab, "flat_slide_cancel_pass", res and res <= 162, res, died and ("died " .. died) or "not through")
end }
