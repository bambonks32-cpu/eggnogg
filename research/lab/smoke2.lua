return { wait_ticks = 1, run = function(lab)
  lab.section("real time: hold right from the first tick")
  lab.show(420, "right", nil)
  lab.section("simulated: hold left")
  lab.run(120, "left", nil)
  lab.section("simulated: reset to base then hold right")
  lab.reset()
  lab.run(60, "right", nil)
end }
