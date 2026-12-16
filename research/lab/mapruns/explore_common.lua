return function(lab, sel)
  local C = lab.include("common")
  local B = lab.include("bot")
  C.start(lab, {})
  lab.kill(1)
  local tr = {}
  local st = C.play(lab, B.reactive({}), nil, { max = 3000,
    each = function(t, lab, st)
      B.park(lab)
      local p = lab.p(0)
      if t % 4 == 0 then tr[#tr + 1] = ("%d:%.0f,%.0f%s"):format(t, p.x, p.y, p.grounded and "" or "a") end
    end,
    stop = function(t, lab, st) return lab.p(0).dead end })
  lab.note(("EXPLORE map %d: end %s, splits %s, p0 dead at %s, final x %.1f y %.1f"):format(sel, tostring(st.t_end),
    C.fmt_splits(st), C.list(st.d0), lab.p(0).x, lab.p(0).y))
  for i = 1, #tr, 25 do lab.note("TR " .. table.concat(tr, " ", i, math.min(#tr, i + 24))) end
end
