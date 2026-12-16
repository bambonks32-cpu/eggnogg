-- map 0 (CLASSIC), terrain only: P1 killed at tick 0 by the lab and parked; greedy timing search.
return { map = 0, settle_ticks = 0, run = function(lab)
  local C = lab.include("common"); local B = lab.include("bot"); local R = lab.include("route")
  local J = "right+jump"
  local route = { base = "right", steps = {
    { name = "step5", x = 3040, b = J, sweep = { "x", 2990, 3070 } },
    { name = "h1", x = 3785, b = J, sweep = { "x", 3740, 3806 } },
    { name = "h2", land = true, d = 0, b = J, sweep = { "d", 0, 12 } },
    { name = "h3", land = true, d = 0, b = J, sweep = { "d", 0, 12 } },
    { name = "wj", d = 12, b = J, sweep = { "d", 3, 40 } },
    { name = "wj2", d = 12, b = J, sweep = { "d", 3, 40 } },
    { name = "r9a", x = 4820, b = J, sweep = { "x", 4790, 4836 } },
    { name = "r9b", x = 4985, b = J, sweep = { "x", 4950, 5000 } },
    { name = "r9c", x = 5090, b = J, sweep = { "x", 5060, 5110 } },
    { name = "r9d", x = 5170, b = J, sweep = { "x", 5130, 5190 } },
  } }
  local spec = { setup = function(lab) lab.kill(1) end, each = function(T, lab, st) B.park(lab) end, max = 3000 }
  local st = R.run(lab, route, spec)
  lab.note(("START end %s score %d splits %s dead %s progress %.0f | %s"):format(tostring(st.t_end), R.score(st), C.fmt_splits(st), C.list(st.d0), st.progress or 0, R.describe(st, route)))
  R.search(lab, route, spec, 2, lab.note)
  st = R.run(lab, route, spec)
  lab.note(("BEST end %s splits %s dead %s | %s"):format(tostring(st.t_end), C.fmt_splits(st), C.list(st.d0), R.describe(st, route)))
  lab.note("VALUES " .. R.values(route))
end }
