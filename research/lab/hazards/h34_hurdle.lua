-- MAP=maps/hzE. R7: hurdle (1 tile) under a hanging-spike ceiling; tunnel 2 (x 640-720, clearance 32) hurdle col 9; tunnel 1 (544-624, 16) hurdle col 3.
return function(lab)
  local C = lab.include("common")
  for _, v in ipairs({ { 2, 9, 630 }, { 1, 3, 534 } }) do
    local s = {}
    for jx = 640 + 16 * (v[2] - 9) + 70, 640 + 16 * (v[2] - 9) - 10, -2 do
      lab.reset() lab.place(1, { x = 1045, facing = -1 })
      for _, m in ipairs({ 3, 9, 23, 29 }) do C.set(m, 9, C.SOLID) end
      C.set(v[2], 8, C.SOLID)
      lab.place(0, { x = 820, facing = -1, sword = false }) lab.run(10, nil, nil, { log = false })
      local fin, dead, jumped
      lab.run(250, function(t, L) local p = L.p(0) if not jumped and p.x <= jx then jumped = t return "left+jump" end return "left" end, nil,
        { log = false, each = function(t) local p = lab.p(0) if not dead and p.dead then dead = t end if not fin and p.x <= v[3] and p.grounded then fin = t end end,
          stop = function() return fin or dead end })
      if fin then s[#s + 1] = ("x%d:%d"):format(jx, fin) end
    end
    lab.note(("tunnel n=%d hurdle col %d: takeoff x -> goal tick (only successes): %s"):format(v[1], v[2], #s > 0 and table.concat(s, " ") or "NONE"))
  end
  -- control: same course without ceiling spikes is not available on this map; plain run with no hurdle:
  lab.reset() lab.place(1, { x = 1045, facing = -1 })
  for _, m in ipairs({ 3, 9, 23, 29 }) do C.set(m, 9, C.SOLID) end
  lab.place(0, { x = 820, facing = -1, sword = false }) lab.run(10, nil, nil, { log = false })
  local fin
  lab.run(250, "left", nil, { log = false, each = function() if not fin and lab.p(0).x <= 630 then fin = true lab.note("no hurdle: x<=630 at tick (see next)") end end, stop = function() return fin end })
end
