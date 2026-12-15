-- run the wall demos on map lab/things/maps/box (MAP=...)
return function(lab)
  for _, n in ipairs({ "self_ricochet", "wall_return", "ref3_bank" }) do local f = lab.include(n); f(lab) end
end
