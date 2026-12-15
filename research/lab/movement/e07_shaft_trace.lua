local function short(p) return ("%s/%.2f,%.2f/%.3f,%.3f/w%d/c%d/sp%d/col%02x/b%d"):format(p.st, p.x, p.y, p.vx, p.vy, p.wj, p.c88, p.sprite, p.col, p.jump_buf) end
local width = 3
BUILD = function() blank(11); box(0, 0, 32, 0, false); box(14, 1, 14, 10, true); box(15 + width, 1, 15 + width, 10, true) end
local cx = tx(15) + width * 8
sec("trace w3 spam dir=sign(vx)")
setup(cx - 3, false, fy(11))
local r = trace(170, function(t) local p = P(0); local d = (p.vx < 0) and "left" or "right"; return ((t % 2 == 1) and "jump+" or "") .. d end)
for t = 1, 170 do note(t .. " " .. short(r[t])) end
