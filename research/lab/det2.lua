local function script0() return {{1, 60, "right"}, {70, 70, "attack"}, {100, 100, "up"}, {130, 130, "attack"}, {160, 240, "right"}, {250, 250, "jump"}, {262, 300, "attack"}, {301, 330, "left"}, {340, 400, "down"}} end
local function script1() return {{1, 50, "left"}, {72, 72, "attack"}, {110, 110, "down"}, {135, 300, "left"}, {310, 310, "jump"}, {320, 321, "attack"}, {350, 420, "right"}} end
return function(lab)
  lab.section("simulated")
  lab.run(450, script0(), script1(), { things = true, globals = true })
  lab.section("real time")
  lab.reset()
  lab.show(450, script0(), script1(), { things = true, globals = true })
end
