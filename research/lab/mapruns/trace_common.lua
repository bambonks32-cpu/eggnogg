-- Replay a plan and print a compact trace between ticks a and b (every `step` ticks) plus every death/crossing.
return function(lab, plan, spec, a, b, step)
  local C = lab.include("common"); local P = lab.include("planner")
  local rows = {}
  local s0 = spec.each
  local prev = {}
  spec.each = function(T, lab, st)
    if s0 then s0(T, lab, st) end
    local p, q = lab.p(0), lab.p(1)
    local key = ("%d%d%d%d"):format(p.state, q.state, p.sword and 1 or 0, q.sword and 1 or 0)
    if T >= a and T <= b and (T % step == 0 or key ~= prev.key) then
      rows[#rows + 1] = ("%d:%s p0 %.0f,%.0f s%d%s%s | p1 %.0f,%.0f s%d%s fz%d inv%d"):format(T, P.buttons(plan, T, spec.base):gsub("right", "R"):gsub("jump", "J"):gsub("attack", "A"):gsub("down", "D"):gsub("up", "U"),
        p.x, p.y, p.state, p.sword and "W" or "-", p.grounded and "" or "a", q.x, q.y, q.state, q.sword and "W" or "-",
        lab.peek(1, 0x0D, "u8"), lab.peek(1, 0x7C, "u8"))
    end
    prev.key = key
  end
  local st = P.sim(lab, plan, spec)
  spec.each = s0
  for i = 1, #rows, 8 do lab.note("TRACE " .. table.concat(rows, " ; ", i, math.min(#rows, i + 7))) end
  lab.note(("TRACE end %s splits %s d1 %s"):format(tostring(st.t_end), C.fmt_splits(st), C.list(st.d1)))
  return st
end
