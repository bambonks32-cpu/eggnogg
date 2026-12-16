-- Fleche off a ledge (ENV=ledges): a fleche started 40 px before the pit5 edge carries the player into the pit
return function(lab) local D = lab.include("D").init(lab)
  D.setup(840, -1, true, 1000, -1, true)
  lab.run(200, "left", nil, { log = false, stop = function() return lab.peek(0, 0x24, "f32") <= 760 end })
  local r = D.rec(60, function(t) return t == 1 and "left+attack" or "left" end)
  local d = D.first(r, function(x) return x.dead end)
  D.res("t27_fleche_off_ledge", d ~= nil, "dead on tick " .. tostring(d))
end
