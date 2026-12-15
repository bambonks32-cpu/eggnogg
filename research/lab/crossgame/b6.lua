-- batch 6 (ENV=flat): passive blade (XG-SWD-3), L+R kick death trace, pit recovery with mashed jump
local function sq(i) return stn(i) == "duck" and L.peek(i, 0x88, "u8") == 2 end

sec("passive blade")
local function walkin(armed0, guard1, mode, d0)
  L.reset()
  L.place(1, { x = 820, facing = -1, sword = true })
  L.place(0, { x = 820 - d0, facing = 1, sword = armed0 })
  L.run(20, nil, guard1, { log = false })
  L.run(120, function(t)
    if mode == "run" then return "right" end
    if mode == "jump" then if t == 1 then return "right+jump" end return "right" end
    if mode == "slide" then if t == 12 then return "right+down+jump" end if t > 12 then return "right+down" end return "right" end
    if mode == "forcerun" then if t == 1 then return "right+down+jump" end return "right" end
  end, guard1, { log = false, events = "quiet" })
  local d0e, d1e = L.find_event("p0", "st", 8), L.find_event("p1", "st", 8)
  local sw0 = L.find_event("p0", "sw", 0)
  return (d0e and ("P0 dies t" .. d0e.t) or "P0 ok") .. " " .. (d1e and ("P1 dies t" .. d1e.t) or "P1 ok") .. (sw0 and " P0 disarmed" or "") ..
    (" x0=%.0f"):format(L.p(0).x)
end
for _, armed0 in ipairs({ false, true }) do
  for _, g in ipairs({ "mid", "up", "down" }) do
    for _, mode in ipairs({ "run", "jump", "slide", "forcerun" }) do
      for _, d0 in ipairs({ 40, 100 }) do
        note(("P0 armed=%s mode=%s from %d px into idle armed P1 guard %s: %s"):format(tostring(armed0), mode, d0, g, walkin(armed0, g ~= "mid" and g or nil, mode, d0)))
      end
    end
  end
end
-- detail one unarmed run-in with rows
sec("passive blade trace")
L.reset()
L.place(1, { x = 820, facing = -1, sword = true })
L.place(0, { x = 720, facing = 1, sword = false })
L.run(5, nil, nil, { log = false })
L.run(45, "right", nil, { events = true })

sec("L+R kick trace")
L.reset()
park1()
L.place(0, { x = 780, facing = 1, sword = false })
L.run(5, nil, nil, { log = false, each = function() L.poke(1, 0x0D, "i8", 120) end })
L.run(30, function(t) if t == 20 then return "left+right+attack" end return "left+right" end, nil, { events = true, each = function() L.poke(1, 0x0D, "i8", 120) end })
note(("hp0=%d"):format(L.peek(0, 0x9A, "i8")))

sec("pit recovery mash")
local function pit(w, speed, hold, mashfrom)
  L.reset()
  park1()
  box(0, 2, 32, 8, false)
  box(20, 9, 19 + w, 11, false)
  L.place(0, { x = tx(20) - 40, y = FLOOR, facing = 1, sword = false })
  local leave, wj
  L.run(200, function(t)
    local p = L.p(0)
    if not leave and not p.grounded and t > 2 then leave = t end
    local s = ""
    if not leave then
      if speed == "run" or (speed == "walk" and t % 4 == 0) then s = "right" end
    else
      s = hold or ""
      if t >= leave + mashfrom and (t - leave) % 2 == 0 then s = s .. (s ~= "" and "+" or "") .. "jump" end
    end
    return s ~= "" and s or nil end, nil, { log = false, events = "quiet", each = function() L.poke(1, 0x0D, "i8", 120) end })
  local maxwj = 0
  for _, e in ipairs(L.last_events) do if e.who == "p0" and e.what == "wj" and (e.to or 0) > maxwj then maxwj = e.to end end
  local p = L.p(0)
  local r = L.find_event("p0", "st", 8) and "D" or (p.x > tx(20 + w) and "R" or (p.x < tx(20) and "L" or "?"))
  return r .. maxwj
end
for _, w in ipairs({ 2, 3, 4 }) do
  for _, sp in ipairs({ "run", "walk" }) do
    lab.table(("pit %d wide, %s off the left edge, then hold X and mash jump from leave+m; result side + wall jumps used"):format(w, sp),
      { "none", "left", "right" }, lab.range(6, 30, 4), function(h, m) return pit(w, sp, h ~= "none" and h or nil, m) end, { corner = "hold / m" })
  end
end
