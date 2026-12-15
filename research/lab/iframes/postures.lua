-- posture builders for the victim (player 1). Each returns true when player 1 is in the posture
-- (state ready to be saved). p0 is parked far away unless stated. MAP=map_ifr coordinates.
local P = {}
local lab, C
function P.init(l, c) lab, C = l, c end

local VX = 1400          -- victim x on open floor (centre room, between ceiling block and steps)
P.VX = VX

local function park0(x) C.put(0, x or 1700 - 400, 1, true) end   -- p0 far (x 1300?) set below

local function base(sword, facing)
  lab.reset()
  C.put(0, 1150, 1, true)          -- p0 far left, not in fencing range
  C.put(1, VX, facing or -1, sword)
  lab.run(12, nil, nil, { log = false })
end

local function run_until(n, in1, cond)
  for t = 1, n do
    lab.run(1, nil, type(in1) == "function" and in1(t) or in1, { log = false })
    if cond and cond(t) then return true end
  end
  return cond == nil
end

P.list = {}
local function add(name, fn) P.list[#P.list + 1] = { name = name, fn = fn } end

add("armed stance mid", function() base(true) return true end)
add("armed stance high", function() base(true) lab.run(12, nil, "up", { log = false }) return true end)
add("armed stance low", function() base(true) lab.run(12, nil, "down", { log = false }) return true end)
add("unarmed stance", function() base(false) return true end)
add("armed run (tick 20)", function() base(true, -1) C.put(1, 1500, -1, true) lab.run(20, nil, "left", { log = false }) return true end)
add("unarmed run (tick 20)", function() base(false, -1) C.put(1, 1500, -1, false) lab.run(20, nil, "left", { log = false }) return true end)
add("armed rising (jump t4)", function() base(true) lab.run(4, nil, { { 1, 1, "jump" } }, { log = false }) return true end)
add("armed apex (jump t17)", function() base(true) lab.run(17, nil, { { 1, 1, "jump" } }, { log = false }) return true end)
add("armed falling (jump t28)", function() base(true) lab.run(28, nil, { { 1, 1, "jump" } }, { log = false }) return true end)
add("unarmed rising (jump t4)", function() base(false) lab.run(4, nil, { { 1, 1, "jump" } }, { log = false }) return true end)
add("unarmed falling (jump t28)", function() base(false) lab.run(28, nil, { { 1, 1, "jump" } }, { log = false }) return true end)
add("armed duck (t8)", function() base(true) lab.run(8, nil, { { 1, 8, "down" }, { 1, 1, "jump" } }, { log = false }) return true end)
add("unarmed duck (t8)", function() base(false) lab.run(8, nil, { { 1, 8, "down" }, { 1, 1, "jump" } }, { log = false }) return true end)
add("armed slide (t4)", function() base(true) C.put(1, 1500, -1, true)
  lab.run(24, nil, { { 1, 24, "left" }, { 21, 24, "down" }, { 21, 21, "jump" } }, { log = false }) return true end)
add("unarmed slide (t4)", function() base(false) C.put(1, 1500, -1, false)
  lab.run(24, nil, { { 1, 24, "left" }, { 21, 24, "down" }, { 21, 21, "jump" } }, { log = false }) return true end)
add("armed crawl", function() base(true) C.put(1, 1500, -1, true)
  lab.run(140, nil, { { 1, 140, "left" }, { 21, 140, "down" }, { 21, 21, "jump" } }, { log = false }) return true end)
add("armed stab (t2)", function() base(true) lab.run(2, nil, { { 1, 1, "attack" } }, { log = false }) return true end)
add("armed stab (t8)", function() base(true) lab.run(8, nil, { { 1, 1, "attack" } }, { log = false }) return true end)
add("armed throw windup (t8)", function() base(true) C.put(1, 1500, -1, true)
  lab.run(28, nil, { { 1, 28, "left" }, { 20, 28, "attack" } }, { log = false }) return true end)
add("armed fleche (t6)", function() base(true) C.put(1, 1500, -1, true)
  lab.run(26, nil, { { 1, 26, "left" }, { 20, 20, "attack" } }, { log = false }) return true end)
add("armed wall cling", function() base(true) C.put(1, 1100, -1, true)
  lab.run(40, nil, { { 1, 40, "left" }, { 2, 2, "jump" } }, { log = false }) return true end)
add("unarmed wall cling", function() base(false) C.put(1, 1100, -1, false)
  lab.run(40, nil, { { 1, 40, "left" }, { 2, 2, "jump" } }, { log = false }) return true end)
add("just respawned (t3)", function() base(true) lab.kill(1) lab.run(122, nil, nil, { log = false })
  C.inv(1) return true end)

return P
