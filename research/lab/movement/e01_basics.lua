sec("grid")
for r = 0, 11 do
  local s = ""
  for c = 0, 98 do s = s .. (L.solid(c*16+8, r*16+8) and "@" or ".") end
  note(("r%02d %s"):format(r, s))
end
local p0, p1 = P(0), P(1)
note(("base p0 %s x%.2f y%.2f sw%s  p1 %s x%.2f y%.2f room %d"):format(p0.st, p0.x, p0.y, tostring(p0.sword), p1.st, p1.x, p1.y, L.active_room()))
for _, sw in ipairs({false, true}) do
  sec("run accel sword=" .. tostring(sw))
  setup(560, sw)
  local r = trace(40, "right")
  dump(r, 1, 40)
  sec("release glide sword=" .. tostring(sw))
  local x0 = P(0).x
  r = trace(30, nil)
  dump(r, 1, 30)
  sec("jump standstill sword=" .. tostring(sw))
  setup(700, sw)
  r = trace(45, {{1,1,"jump"}})
  dump(r, 1, 45)
  sec("jump from full run sword=" .. tostring(sw))
  setup(560, sw)
  L.run(60, "right", nil, {log=false})
  local xs = P(0).x
  note("start x " .. f2(xs) .. " vx " .. f3(P(0).vx))
  r = trace(45, {{1,1,"right+jump"},{2,45,"right"}})
  dump(r, 1, 45)
end
