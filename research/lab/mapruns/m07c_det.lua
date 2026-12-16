return { map = 0, settle_ticks = 0, run = function(lab)
  local C = lab.include("common"); local P = lab.include("planner")
  local plan = { { t = 1, name = "open_throw", parts = { { 0, "right", 1 }, { 1, "right+attack", 18 } } },
    { t = 120, name = "jump", parts = P.A.jump.parts } }
  local spec = { max = 600 }
  local bad = {}
  for k = 1, 236 do
    spec.each = function(T, lab, st) if T == k then lab.save() end end
    local st = P.sim(lab, plan, spec)
    if st.d0[1] ~= 364 then bad[#bad + 1] = k .. ":" .. tostring(st.d0[1]) end
  end
  lab.note("single save at tick k changes the death tick: " .. table.concat(bad, " "))
  -- what differs right after a save at a bad tick? compare player bytes one tick later
end }
