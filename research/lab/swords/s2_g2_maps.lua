-- Block G2: terrain spots on a built-in map's centre room (run once per map via s2_g2_m0/m2/m3 wrappers)
local C
return function(lab, sel)
  C = lab.include("s2_common"); C.setup(lab)
  local p0, p1 = lab.p(0), lab.p(1)
  local room = lab.active_room()
  local rx0 = 528 * room
  lab.note(("G2 map %d: start p0 x%.1f y%.2f, p1 x%.1f y%.2f, active room %d (x %d..%d)"):format(sel, p0.x, p0.y, p1.x, p1.y, room, rx0, rx0 + 528))
  -- profile: per 8 px column, the floor top under y=0.. and the free height above it
  local prof = {}
  for x = rx0 + 4, rx0 + 524, 8 do
    local fy
    for y = 2, 190 do if lab.solid(x, y) and not lab.solid(x, y - 1) and y > 20 then fy = y; break end end
    local clear = 0
    if fy then for y = fy - 1, 0, -1 do if lab.solid(x, y) then break end; clear = clear + 1 end end
    prof[#prof + 1] = ("%d:%s/%d"):format(x, fy and tostring(fy) or "-", clear)
  end
  lab.note("G2 profile x:floorTop/clearance(px): " .. table.concat(prof, " "))
  -- duel battery at the start positions and at offsets
  local function duel(xa, xb, ina, inb, n)
    lab.reset()
    lab.place(0, { x = xa, facing = 1, sword = true }); lab.place(1, { x = xb, facing = -1, sword = true })
    lab.run(20, nil, nil, { log = false })
    local ya, yb = lab.p(0).y, lab.p(1).y
    local r = C.trial(n or 160, ina, inb, { tail = 30 })
    return C.oc(r), ya, yb
  end
  local tests = {
    { "stab mid vs high g30", 30, C.sched({ { 1, 1, "attack" } }), "up" },
    { "block mid g30", 30, C.sched({ { 1, 1, "attack" } }), nil },
    { "press disarm g20", 20, C.sched({ { 1, 99, "up" }, { 4, 4, "attack" } }), nil },
    { "press off g20", 20, C.sched({ { 1, 99, "up" }, { 12, 12, "attack" } }), nil },
    { "high fleche g64", 64, C.sched({ { 1, 99, "right+up" }, { 8, 8, "attack" } }), nil },
    { "jump-in low vs high g40", 40, C.sched({ { 1, 99, "right+down" }, { 1, 1, "jump" }, { 10, 10, "attack" } }), "up" },
    { "throw flat g100", 100, C.sched({ { 1, 99, "right" }, { 2, 18, "attack" } }), nil },
    { "walk mid vs high g40", 40, "right", "up" },
  }
  lab.section("G2 battery along the centre room: left player x = xa, right player xa+gap (both placed on the first floor)")
  for xa = rx0 + 40, rx0 + 480, 40 do
    local cells = {}
    for _, T in ipairs(tests) do
      local o, ya, yb = duel(xa, xa + T[2], T[3], T[4])
      cells[#cells + 1] = ("%s=%s(y%.0f/%.0f)"):format(T[1], o, ya, yb)
    end
    lab.note(("G2 xa %d: %s"):format(xa, table.concat(cells, " | ")))
  end
end
