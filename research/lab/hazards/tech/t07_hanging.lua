-- MAP=maps/hzE. Standing jump under 16 px clearance dies; under 32 px clearance lives (player 1 kept far, not parked).
return function(lab)
  local C = lab.include("common")
  local function j(x) lab.reset() lab.place(1, { x = 1045, facing = -1 }) for _, m in ipairs({ 3, 9, 23, 29 }) do C.set(m, 9, C.SOLID) end
    lab.place(0, { x = x, facing = 1, sword = false, from_y = 120 }) lab.run(10, nil, nil, { log = false }) lab.run(60, { { 1, 1, "jump" } }, nil, { log = false }) return lab.p(0).dead end
  local a, b = j(574), j(670)
  lab.note(("t07 hanging spikes: 16px dead=%s, 32px dead=%s -> %s"):format(tostring(a), tostring(b), (a and not b) and "WORKS" or "FAILS"))
end
