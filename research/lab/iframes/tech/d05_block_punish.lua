-- MAP: geo_flat
-- Block punish: block a mid stab at gap 20, hold down, stab 13 ticks after the block -> the stabber dies.
return function(lab)
  lab.reset(); H.put(lab, 0, 1300, 1, true); H.put(lab, 1, 1320, -1, true)
  lab.run(22, nil, nil, { log = false })
  local contact, dead
  lab.run(80, { { 1, 1, "attack" } }, function(t)
    if not contact and lab.peek(1, 0x99, "i8") < 0 then contact = t end
    if contact then if t == contact + 13 then return "down+attack" end if t >= contact + 8 then return "down" end end
  end, { log = false, each = function(t) if lab.p(0).dead then dead = dead or t end end })
  H.res(lab, dead ~= nil and not lab.p(1).dead, ("block on %s, stabber dead on %s"):format(tostring(contact), tostring(dead)))
end
