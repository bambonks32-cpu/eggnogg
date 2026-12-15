sec("tile edit test")
note("solid before " .. tostring(L.solid(tx(10)+8, ty(7)+8)))
box(10, 7, 10, 8, true)
note("solid after set " .. tostring(L.solid(tx(10)+8, ty(7)+8)) .. " w=" .. L.peek(0x54a1e8,0,"i32") .. " h=" .. L.peek(0x54a1ec,0,"i32"))
L.reset()
note("solid after reset " .. tostring(L.solid(tx(10)+8, ty(7)+8)))
-- walk into a 2-high wall
BUILD = function() box(10, 7, 10, 8, true) end
setup(tx(5), false)
local r = trace(60, "right")
dump(r, 1, 60)
L.shot("e02")
