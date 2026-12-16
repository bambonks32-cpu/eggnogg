-- MAP=maps/rooms9: leader enters the next room: old room swords deleted, new room * swords spawned
return function(lab)
  local C = lab.include("common"); C.reset(lab)
  lab.kill(1)
  local cross
  lab.run(400, function() return cross and "" or "right" end, nil, { log = false, each = function(t, lab) if not cross and lab.p(0).x >= 1584 then cross = t end end,
    stop = function(t) return cross and t > cross + 40 end })
  local xs = {}
  for _, th in ipairs(lab.things()) do if th.type == 2 then xs[#xs + 1] = math.floor(th.x + 0.5) end end
  table.sort(xs)
  local ok = (#xs == 2 and xs[1] == 1752 and xs[2] == 1944)
  lab.note((ok and "WORKS" or "FAILS") .. " t11_room_refill: swords now at " .. table.concat(xs, ","))
end
