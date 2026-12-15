-- Throw twice: throw, run to a spare lying sword 16 px ahead, slide pickup, throw again (c6: 55 ticks between releases).
return function(lab)
  local K = lab.include("tk")
  K.setup(lab, 600, 1000, false)
  lab.spawn_sword(616, 149.9, 0, 0, 0); lab.run(3, nil, nil, { log = false })
  local rel, n, w2, armed = {}, 0, nil, nil
  local seen = {}
  for _, t in ipairs(lab.things()) do if t.type == 2 then seen[t.ptr] = true end end
  lab.run(200, function(t, lab)
    local p = lab.p(0)
    if t <= 21 then if t == 1 then return "right" end; return t <= 16 and "right+attack" or "attack" end
    if not p.sword then
      if p.state == 3 then return "right+down" end
      local sx
      for _, s in ipairs(lab.things()) do if s.type == 2 and math.abs(s.vx) < 0.5 and s.x > p.x - 10 and s.x < p.x + 60 then sx = s.x end end
      if sx and sx - p.x < 22 and p.vx > 1.0 and p.state == 0 then return "right+down+jump" end
      return "right"
    end
    armed = armed or t
    if p.state == 4 then return "right+attack" end
    if p.state == 0 and p.grounded and t > armed then w2 = w2 or t; return t == w2 and "right+attack" or "right" end
    return "right"
  end, nil, { log = false, each = function(t, lab)
    for _, s in ipairs(lab.things()) do if s.type == 2 and not seen[s.ptr] then seen[s.ptr] = true; rel[#rel + 1] = t end end
  end, stop = function() return #rel >= 2 end })
  local gap = rel[2] and rel[2] - rel[1]
  return K.report(lab, "rearm_double", gap ~= nil and gap <= 60, "releases " .. table.concat(rel, ",") .. " gap " .. tostring(gap))
end
