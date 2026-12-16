-- map 0 (CLASSIC) terrain only (P1 killed by the lab at tick 0 and parked): greedy planner + refinement.
return { map = 0, settle_ticks = 0, run = function(lab)
  local C = lab.include("common"); local B = lab.include("bot"); local P = lab.include("planner")
  local spec = { setup = function(lab) lab.kill(1) end, each = function(T, lab, st) B.park(lab) end, max = 3000, stuck = 40 }
  local plan = {}
  local st = P.build(lab, plan, spec, { { b = "right+jump", n = 1 } }, lab.note, { window = 60, horizon = 150 })
  lab.note(("BUILT end %s splits %s | %s"):format(tostring(st.t_end), C.fmt_splits(st), P.fmt(plan)))
  local T = P.refine(lab, plan, spec, 6, lab.note, 2)
  st = P.sim(lab, plan, spec)
  lab.note(("REFINED end %s splits %s | %s"):format(tostring(st.t_end), C.fmt_splits(st), P.fmt(plan)))
end }
