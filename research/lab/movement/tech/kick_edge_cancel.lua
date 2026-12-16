return function(lab)
local C = lab.include("common"); C.init(lab)
local function flat() C.box(0, 2, 32, 11, false); C.box(0, 9, 32, 11, true) end
local function verdict(name, ok, msg) lab.note((ok and "WORKS " or "FAILS ") .. name .. ": " .. msg) end
-- running kick at a 1-tile drop edge: the kick ends on landing (t15), a jump works 7 ticks sooner than on flat
local function drop() C.box(0, 2, 32, 11, false); C.box(0, 10, 32, 11, true); C.box(0, 9, 15, 9, true) end
local function first_jump(geo)
  for d = 1, 40 do
    C.BUILD = geo; C.setup{ x = 600, y = C.FLOOR, sword = false }
    local pt
    local r = C.trace(200, function(t, p) if not pt and p.x >= 778 then pt = t; return "attack" end; if not pt then return "right" end; if t == pt + d then return "jump" end; return "" end)
    for t = pt + d, math.min(#r, pt + d + 1) do if r[t].vy < -2 then return d end end
  end
end
local a = first_jump(flat); local b = first_jump(drop)
verdict("kick_edge_cancel", a and b and b <= a - 5, ("first jump after the kick press: flat +%s, at the edge +%s"):format(tostring(a), tostring(b)))
end
