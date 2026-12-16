return function(lab)
local C = lab.include("common"); C.init(lab)
local function flat() C.box(0, 2, 32, 11, false); C.box(0, 9, 32, 11, true) end
local function verdict(name, ok, msg) lab.note((ok and "WORKS " or "FAILS ") .. name .. ": " .. msg) end
-- down+jump pressed 3 ticks before landing = duck on landing; 6 ticks before = nothing
C.BUILD = flat
local function go(k)
  C.setup{ x = 900, y = C.FLOOR - 48, sword = false, settle = 0 }
  local r = C.trace(45, function(t) if t < 27 - k then return "" end; if t == 27 - k then return "down+jump" end; return "down" end)
  local duck = C.first(r, function(p, t) return t >= 27 and p.st == "duck" end)
  local jump = C.first(r, function(p, t) return t > 27 and p.vy < -1 end)
  return duck, jump
end
local d3, j3 = go(3); local d6, j6 = go(6)
verdict("landing_duck_buffer", d3 and not j3 and not d6 and not j6, ("k3: duck t%s jump %s; k6: duck %s jump %s"):format(tostring(d3), tostring(j3), tostring(d6), tostring(j6)))
end
