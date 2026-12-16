-- WORKS 15: armed p0 hangs on a wall (face x 720) at 23.7 px; holds attack 16 ticks: the sword thrown from the wall kills a
-- HIGH guard 80 px away. (8.1)
return function(lab)
  local D = lab.include("dlib")
  lab.reset(); D.box(10, 11, 10, 21)
  lab.place(0, { x = 722, facing = -1, sword = true }); lab.place(1, { x = 800, facing = -1, sword = true })
  D.run(lab, 40, function(t) return t == 1 and "jump+left" or "left" end, "up")
  D.run(lab, 120, function(t) return t <= 16 and "attack" or "" end, "up")
  return D.ok(lab, 15, "cling throw", D.dead(lab, 1) and not D.dead(lab, 0), "p1 dead=" .. tostring(D.dead(lab, 1)))
end
