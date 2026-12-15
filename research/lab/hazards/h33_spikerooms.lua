-- MAP=maps/hzG. R6 carpet run; R10 spike-field blast drill (mine col 27 cx 968, field 864-960).
return function(lab)
  local C = lab.include("common")
  lab.section("R6 carpet")
  for _, v in ipairs({ { "run", nil }, { "stop at edge 20", 20 }, { "stop at edge 40", 40 } }) do
    lab.reset() lab.place(1, { x = 560, facing = 1 }) lab.place(0, { x = 760, facing = 1, sword = false }) lab.run(1, nil, nil, { log = false })
    local fin, dead, stopped
    lab.run(400, function(t, L) local p = L.p(0)
      if v[2] and p.x >= 840 and not stopped then stopped = t end
      if stopped and t < stopped + v[2] then return nil end
      return "right" end, nil, { log = false, each = function(t)
        if not dead and lab.p(0).dead then dead = t end
        if not fin and lab.p(0).x >= 1040 then fin = t end end, stop = function() return fin or dead end })
    lab.note(("R6 %s: goal x>=1040 at %s, dead %s"):format(v[1], tostring(fin), tostring(dead)))
  end
  lab.section("R10 spike blast drill")
  for _, dx in ipairs({ 22, 24, 26, 28, 30, 32 }) do
    local s = {}
    for _, rev in ipairs({ 0, 5, 10, 20 }) do
      lab.reset()
      lab.place(1, { x = 968 - dx, facing = 1, sword = false })
      lab.place(0, { x = 1030, facing = -1, sword = false })
      lab.run(1, nil, nil, { log = false })
      local lit, d0, d1, fin
      lab.run(200, function(t, L) if not lit then return "left" end if t < lit + rev then return nil end return "right" end, nil,
        { log = false, each = function(t)
          if not lit and C.thing(lab, 4) then lit = t end
          if not d0 and lab.p(0).dead then d0 = t end
          if not d1 and lab.p(1).dead then d1 = t end
        end, stop = function(t) return lit and t > lit + 50 end })
      s[#s + 1] = ("wait%d: lit%s dummy%s p0%s"):format(rev, tostring(lit), d1 and ("K" .. d1) or "alive", d0 and ("K" .. d0) or "ok")
    end
    lab.note(("dummy on the field at mine-%d: %s"):format(dx, table.concat(s, " | ")))
  end
end
