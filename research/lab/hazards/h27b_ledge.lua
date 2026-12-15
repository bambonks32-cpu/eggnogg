-- MAP=maps/hzG. Run off / slide off a raised floor (cols 13-20, k tiles) onto the spike field at x 864.
return function(lab)
  local C = lab.include("common")
  for k = 1, 3 do
    local s = {}
    for _, mode in ipairs({ "run", "slide", "jumpoff" }) do
      lab.reset() lab.place(1, { x = 1045, facing = -1 })
      C.box(13, 9 - k, 20, 8, C.SOLID)
      lab.place(0, { x = 740, facing = 1, sword = false, from_y = 0 }) lab.run(20, nil, nil, { log = false })
      local d, vy, prev = nil, nil, 0
      lab.run(150, function(t, L)
        local p = L.p(0)
        if mode == "slide" and p.x > 820 then return "right+down" .. ((p.x < 824) and "+jump" or "") end
        if mode == "jumpoff" and p.x > 858 and p.x < 862 then return "right+jump" end
        return "right" end, nil, { log = false, each = function(t) local p = lab.p(0) if not d and p.dead then d = p.x vy = prev end prev = p.vy end })
      s[#s + 1] = ("%s:%s"):format(mode, d and ("DEAD x%.0f vy%.2f"):format(d, vy) or ("ok x%.0f"):format(lab.p(0).x))
    end
    lab.note(("ledge %d px above the spikes: %s"):format(16 * k, table.concat(s, " | ")))
  end
end
