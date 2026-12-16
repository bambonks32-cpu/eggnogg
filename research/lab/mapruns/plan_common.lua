-- Build + refine a route for one map / opponent / opening. args: { sel, opp = "idle"|"cpu"|"none",
-- opening = group or nil, unarmed_terrain = bool, actions = {names}, label, window, horizon, refine_r }
return function(lab, a)
  local C = lab.include("common"); local B = lab.include("bot"); local P = lab.include("planner")
  local spec = { max = a.max or 3500, stuck = a.stuck or 40, cpu = a.opp == "cpu", seed = a.seed, block_limit = a.block_limit or 12 }
  if a.opp == "none" then
    spec.setup = function(lab) lab.kill(1) if a.unarmed_terrain then lab.place(0, { sword = false }) end end
    spec.each = function(T, lab, st) B.park(lab) end
  end
  local plan = {}
  if a.opening then plan[1] = a.opening end
  local acts = P.acts(a.actions or { "jump" })
  local t0 = os.clock()
  local near = a.near_actions and P.acts(a.near_actions) or nil
  local st = P.build(lab, plan, spec, acts, lab.note, { window = a.window or 60, horizon = a.horizon or 150,
    near_actions = near, min_t = a.min_t, max_groups = a.max_groups or 60, patience = a.patience or 3 })
  lab.note(("BUILT %s end %s splits %s p1deaths %s | %s  (%.0fs)"):format(a.label, tostring(st.t_end), C.fmt_splits(st), C.list(st.d1), P.fmt(plan), os.clock() - t0))
  if a.refine_r ~= 0 then
    P.refine(lab, plan, spec, a.refine_r or 5, lab.note, a.passes or 2)
    st = P.sim(lab, plan, spec)
    lab.note(("REFINED %s end %s splits %s p1deaths %s | %s  (%.0fs)"):format(a.label, tostring(st.t_end), C.fmt_splits(st), C.list(st.d1), P.fmt(plan), os.clock() - t0))
  end
  return plan, st, spec
end
