return { map = 0, settle_ticks = 0, run = function(lab)
  local C = lab.include("common"); local P = lab.include("planner")
  local plan = { { t = 1, name = "open_throw", parts = { { 0, "right", 1 }, { 1, "right+attack", 18 } } },
    { t = 120, name = "jump", parts = P.A.jump.parts } }
  local spec = { max = 600 }
  local function show(tag, st)
    lab.note(("%s: end %s d0 %s d1 %s best_x %.1f best_t %d splits %s last %s"):format(tag, tostring(st.t_end), C.list(st.d0), C.list(st.d1), st.best_x, st.best_t, C.fmt_splits(st), tostring(st.t_last)))
  end
  show("plain1", P.sim(lab, plan, spec))
  show("plain2", P.sim(lab, plan, spec))
  local ring = { keep = 1000 }
  show("ring", P.sim(lab, plan, spec, nil, nil, ring))
  show("plain3", P.sim(lab, plan, spec))
  show("from200", P.sim(lab, plan, spec, ring[200]))
  show("from300", P.sim(lab, plan, spec, ring[300]))
  local ring2 = { every = 10 }
  show("ring10", P.sim(lab, plan, spec, nil, nil, ring2))
end }
