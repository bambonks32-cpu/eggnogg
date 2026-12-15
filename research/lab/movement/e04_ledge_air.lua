local function seqs(r, a, b, f)
  local s = {}
  for t = a, math.min(b, #r) do s[#s+1] = f(r[t], t) end
  return table.concat(s, " ")
end
-- ledge at x = tx(16) = 784, lower floor row 11
BUILD = function() blank(9); box(16, 9, 32, 10, false) end
sec("run off ledge, no jump (T3)")
setup(tx(2), false)
local r = trace(140, "right")
local leave
for t = 1, #r do if r[t].st == "jump" then leave = t break end end
note("leave tick " .. leave .. " x " .. f2(r[leave].x))
dump(r, leave - 2, leave + 22)
sec("coyote sweep (T1), unarmed full run, press jump at leave+d")
for d = -4, 9 do
  setup(tx(2), false)
  local jt = leave + d
  r = trace(leave + 30, function(t) if t == jt then return "right+jump" end return "right" end)
  local minvy, jumped = 99, false
  for t = jt, jt + 3 do if r[t] and r[t].vy < -2 then jumped = true end end
  note(("d=%d jumped=%s  %s"):format(d, tostring(jumped), seqs(r, jt - 1, jt + 3, function(p) return p.st .. "/" .. f2(p.x) .. "/" .. f2(p.y) .. "/" .. f3(p.vx) .. "/" .. f3(p.vy) .. "/w" .. p.wj end)))
end
sec("coyote with jump pressed (buffered) before leaving while holding down")
for d = -10, 0 do
  setup(tx(2), false)
  local jt = leave + d
  r = trace(leave + 20, function(t) if t == jt then return "right+down+jump" end if t >= jt and t < leave then return "right+down" end return "right" end)
  note(("d=%d  %s"):format(d, seqs(r, leave - 1, leave + 2, function(p) return p.st .. "/" .. f2(p.y) .. "/" .. f3(p.vx) .. "/" .. f3(p.vy) end)))
end
sec("slow walk-off ledge kick (T6)")
-- stand at various x near the edge, tap right 1 tick (stance glide) and press jump at various ticks
for _, x0 in ipairs({778, 780, 782, 783}) do
  for _, tap in ipairs({1, 2, 3}) do
    setup(x0, false)
    r = trace(40, {{1, tap, "right"}})
    local lv
    for t = 1, #r do if r[t].st == "jump" then lv = t break end end
    if lv then
      local out = {}
      for d = 0, 12 do
        setup(x0, false)
        local rr = trace(lv + d + 6, function(t) if t <= tap then return "right" end if t == lv + d then return "jump" end return "" end)
        local p = rr[lv + d]
        local q = rr[lv + d + 1]
        out[#out+1] = ("d%d:%s x%.1f y%.1f vx%.2f vy%.2f w%d"):format(d, p.st, p.x, p.y, q.vx, q.vy, q.wj)
      end
      note(("x0 %d tap %d leave %d x%.2f: "):format(x0, tap, lv, r[lv].x) .. table.concat(out, " | "))
    else note(("x0 %d tap %d: never left"):format(x0, tap)) end
  end
end
sec("fall from height, terminal and strafe (T22)")
BUILD = function() blank(11); box(0, 3, 10, 3, true) end
for _, inp in ipairs({"", "right", "left"}) do
  setup(tx(10) + 10, false, fy(3), -1)
  -- walk off left edge? platform cols 0..10, player at right end; push right off it
  r = trace(120, function(t) if t <= 6 then return "right" end return inp end)
  local mx, land = 0, nil
  for t = 1, #r do if r[t].vy > mx then mx = r[t].vy end if not land and r[t].st ~= "jump" and t > 8 then land = t end end
  note(("hold '%s': max vy %.3f land tick %s"):format(inp, mx, tostring(land)))
  dump(r, 1, land and land + 1 or 60)
end
sec("air kick carry (T10) and plain jump compare, unarmed")
BUILD = function() blank(9) end
for _, at in ipairs({0, 1, 3, 5, 10, 17, 25, 30, 33, 34, 35}) do
  setup(tx(1), false)
  L.run(60, "right", nil, { log = false })
  local xs = P(0).x
  r = trace(80, function(t) if t == 1 then return "right+jump" end if at > 0 and t == 1 + at then return "right+attack" end return "right" end)
  local land
  for t = 2, #r do if r[t].st ~= "jump" and r[t].st ~= "kick" then land = t break end end
  local kst = {}
  note(("attack at jump+%d: land/end tick %s x %.2f  dist %.2f | %s"):format(at, tostring(land), land and r[land].x or -1, land and r[land].x - xs or -1,
    seqs(r, 1 + at, 1 + at + 4, function(p) return p.st .. "/sp" .. p.sprite .. "/" .. f3(p.vx) .. "/" .. f3(p.vy) end)))
  if at == 10 or at == 33 or at == 34 then dump(r, 1, math.min(#r, (land or 70) + 30)) end
end
