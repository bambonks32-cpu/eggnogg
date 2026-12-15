-- MAP=tools/cloud/test_arena. A kicked dummy buffers jump during its 27-tick stun: the jump fires on the exit tick hit+28.
return function(lab)
  stand(lab, 760, 1, 788, -1)
  local h, j
  lab.run(80, { { 1, 80, "up" }, { 4, 4, "up+attack" } }, function(t)
    if not h and HP(lab, 1) < 100 then h = t end
    if h and t == h + 20 then return "jump" end end,
    { log = false, each = function(t) if h and not j and lab.p(1).y < 143.5 then j = t end end })
  verdict(lab, "t05 stun exit jump", h and j and (j - h) == 28, ("hit t%s, jump leaves the floor t%s (hit+%s)"):format(tostring(h), tostring(j), tostring(h and j and j - h)))
end
