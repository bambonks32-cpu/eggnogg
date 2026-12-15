-- MAP=<scratch>/lab/unarmed/maps/uhzA. Kick a dummy standing 20 px right of the 16 px deep spike pit (edge x=672) onto the spikes.
return function(lab)
  stand(lab, 720, -1, 692, 1)
  lab.run(80, { { 1, 80, "up" }, { 4, 4, "up+attack" } }, nil, { log = false })
  local p1, p0 = lab.p(1), lab.p(0)
  verdict(lab, "t06 spike pit kick", p1.dead and not p0.dead, ("victim dead=%s x=%.1f y=%.1f"):format(tostring(p1.dead), p1.x, p1.y))
end
