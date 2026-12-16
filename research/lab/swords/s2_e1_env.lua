-- Block E: the duel in environments built by tile edits (centre room cols 0..32, rows 0..11, floor rows 9..11)
local C
local ffi = require("ffi")
local set_tile_fn = ffi.cast("void (__cdecl *)(int, int, int)", 0x434B00)
local SOLID, EMPTY, WATER = 1, 0x14, 0x0f
local function set(c, r, id) set_tile_fn(33 + c, r, id) end
local function box(c1, r1, c2, r2, id) for c = math.min(c1, c2), math.max(c1, c2) do for r = math.min(r1, r2), math.max(r1, r2) do set(c, r, id) end end end
local function col(x) return math.floor((x - 528) / 16) end
-- geometry builders: get (ax, dx) = feet x of the left and right player; return function that edits tiles
-- the left player is at L, the right at R. Pits are cols emptied rows 9..11.
local GEOS = {
  flat = function(L, R) end,
  pitR4 = function(L, R) box(col(R + 4) + 1, 9, 32, 11, EMPTY) end,          -- drop starting 4-19 px behind the right player
  pitR0 = function(L, R) box(col(R) + 1, 9, 32, 11, EMPTY) end,              -- right player standing within 0-15 px of the edge
  pitL0 = function(L, R) box(0, 9, col(L) - 1, 11, EMPTY) end,
  plateau = function(L, R) box(0, 9, col(L) - 1, 11, EMPTY); box(col(R) + 1, 9, 32, 11, EMPTY) end,  -- drops behind both
  wallR = function(L, R) box(col(R) + 1, 6, col(R) + 3, 8, SOLID) end,       -- wall right behind the right player
  wallL = function(L, R) box(col(L) - 3, 6, col(L) - 1, 8, SOLID) end,
  corridor = function(L, R) box(col(L) - 3, 6, col(L) - 1, 8, SOLID); box(col(R) + 1, 6, col(R) + 3, 8, SOLID) end,
  ceil2 = function(L, R) box(0, 2, 32, 6, SOLID) end,                          -- 2-tile clearance (32 px)
  ceil3 = function(L, R) box(0, 2, 32, 5, SOLID) end,                          -- 3-tile clearance (48 px)
  waterR = function(L, R) box(col(R) + 1, 9, 32, 10, WATER) end,               -- water pool behind the right player
  stepR = function(L, R) box(col(L) + 1, 8, 32, 8, SOLID) end,                 -- right player one tile up (step starts 16-31 px right of L)
  stepL = function(L, R) box(0, 8, col(R) - 1, 8, SOLID) end,                  -- left player one tile up
}
local function place(geo, gap, o)
  o = o or {}
  lab_.reset()
  local L = 776 - math.floor(gap / 2); local R = L + gap
  if o.Loff then L = L + o.Loff end
  GEOS[geo](L, R)
  local yL, yR
  lab_.place(0, { x = L, facing = 1, sword = o.s0 ~= false })
  lab_.place(1, { x = R, facing = -1, sword = o.s1 ~= false })
  lab_.run(20, o.pre0, o.pre1, { log = false })
  return L, R
end
-- battery: attacker index a (0 left or 1 right); each test returns outcome code plus who fell
local function code(r)
  local s = C.oc(r)
  return s
end
local TESTS = {
  { "blockM30", 30, {}, function(fw) return C.sched({ { 1, 1, "attack" } }) end, function() return nil end },
  { "killMvsH30", 30, { pd = "up" }, function(fw) return C.sched({ { 1, 1, "attack" } }) end, function() return "up" end },
  { "pressOff20", 20, {}, function(fw) return C.sched({ { 1, 99, "up" }, { 12, 12, "attack" } }) end, function() return nil end },
  { "pressDis20", 20, {}, function(fw) return C.sched({ { 1, 99, "up" }, { 4, 4, "attack" } }) end, function() return nil end },
  { "selfOff20", 20, { pd = "up" }, function(fw) return C.sched({ { 1, 1, "attack" } }) end, function() return "up" end },
  { "bindHL20", 20, { pa = "up", pd = "down" }, function(fw) return C.sched({ { 1, 99, "up" }, { 1, 1, "attack" } }) end, function() return "down" end },
  { "flecheL100", 100, { pd = "down" }, function(fw) return C.sched({ { 1, 99, fw }, { 20, 20, "attack" } }) end, function() return "down" end },
  { "fleBlk100", 100, {}, function(fw) return C.sched({ { 1, 99, fw }, { 20, 20, "attack" } }) end, function() return nil end },
  { "throwN100", 100, {}, function(fw) return C.sched({ { 1, 99, fw }, { 2, 18, "attack" } }) end, function() return nil end },
  { "jumpLvsH40", 40, { pd = "up" }, function(fw) return C.sched({ { 1, 99, fw .. "+down" }, { 1, 1, "jump" }, { 10, 10, "attack" } }) end, function() return "up" end },
  { "walkMvsH40", 40, { pd = "up" }, function(fw) return C.sched({ { 1, 99, fw } }) end, function() return "up" end },
  { "stabvsU30", 30, { du = true }, function(fw) return C.sched({ { 1, 1, "attack" } }) end, function() return nil end },
}
return function(lab)
  lab_ = lab
  C = lab.include("s2_common"); C.setup(lab)
  lab.section("E battery: per geometry, attacker left (p0) and right (p1). cell: outcome, f0/f1 = that player fell below the floor, dx = defender displacement")
  for _, geo in ipairs({ "flat", "pitR4", "pitR0", "pitL0", "plateau", "wallR", "wallL", "corridor", "ceil2", "ceil3", "waterR", "stepR", "stepL" }) do
    for _, a in ipairs({ 0, 1 }) do
      local cells = {}
      for _, T in ipairs(TESTS) do
        local name, gap, opt, ain, din = T[1], T[2], T[3], T[4], T[5]
        local d = 1 - a
        local fw = a == 0 and "right" or "left"
        local pre0 = a == 0 and opt.pa or opt.pd
        local pre1 = a == 0 and opt.pd or opt.pa
        place(geo, gap, { pre0 = pre0, pre1 = pre1, s0 = not (opt.du and d == 0), s1 = not (opt.du and d == 1) })
        local x0d = lab.p(d).x
        local ia, id = ain(fw), din()
        local r = C.trial(160, a == 0 and ia or id, a == 0 and id or ia, { tail = 40 })
        local f0 = lab.p(0).y > 150 and "f0" or ""
        local f1 = lab.p(1).y > 150 and "f1" or ""
        -- report from the attacker's perspective: A = attacker died, V = defender died
        local s = C.oc(r)
        cells[#cells + 1] = ("%s=%s%s%s dx%.0f"):format(name, s, f0, f1, lab.p(d).x - x0d)
      end
      lab.note(("E %-8s attacker p%d: %s"):format(geo, a, table.concat(cells, " | ")))
    end
  end
  -- E2: stabs across a gap of g tiles (pit between the two), both at the edges
  lab.section("E2 across a pit of g tiles: p0 at the left edge, p1 at the right edge; p0 actions vs p1 high guard")
  for g = 1, 3 do
    local row = {}
    for _, act in ipairs({ "stabM", "stabL", "walk", "jumpL", "fleche", "throw" }) do
      lab.reset()
      local c0 = 15
      box(c0 + 1, 9, c0 + g, 11, EMPTY)
      local L = 528 + 16 * c0 + 12; local R = 528 + 16 * (c0 + g + 1) + 4
      lab.place(0, { x = L, facing = 1, sword = true }); lab.place(1, { x = R, facing = -1, sword = true })
      lab.run(20, nil, "up", { log = false })
      local inp
      if act == "stabM" then inp = C.sched({ { 1, 1, "attack" } }) end
      if act == "stabL" then inp = C.sched({ { 1, 99, "down" }, { 6, 6, "attack" } }) end
      if act == "walk" then inp = "right" end
      if act == "jumpL" then inp = C.sched({ { 1, 99, "right+down" }, { 1, 1, "jump" }, { 10, 10, "attack" } }) end
      if act == "fleche" then inp = C.sched({ { 1, 1, "down+jump" }, { 1, 99, "right" }, { 3, 3, "attack" } }) end
      if act == "throw" then inp = C.sched({ { 1, 1, "down+jump" }, { 1, 99, "right" }, { 3, 19, "attack" } }) end
      local r = C.trial(150, inp, "up", { tail = 30 })
      row[#row + 1] = ("%s=%s%s"):format(act, C.oc(r), lab.p(0).y > 150 and "f0" or "")
    end
    lab.note(("E2 pit %d tiles (gap %d px): %s"):format(g, 16 * (g + 1) - 8, table.concat(row, " ")))
  end
  -- E3: 1..3 tile platform for the defender (pits both sides), attacker on the main floor beyond a 1-tile pit
  lab.section("E3 defender alone on a platform w tiles wide (pits both sides, 1-tile pit to the attacker)")
  for w = 1, 3 do
    local row = {}
    for _, act in ipairs({ "stabM", "stabL", "jumpM", "jumpL", "throw", "fleche" }) do
      for _, g in ipairs({ "", "up", "down" }) do
        lab.reset()
        box(15, 9, 15, 11, EMPTY); box(16 + w, 9, 32, 11, EMPTY)
        local L = 528 + 16 * 15 - 6; local R = 528 + 16 * 16 + math.floor(8 * w)
        lab.place(0, { x = L, facing = 1, sword = true }); lab.place(1, { x = R, facing = -1, sword = true })
        lab.run(20, nil, g, { log = false })
        local inp
        if act == "stabM" then inp = C.sched({ { 1, 1, "attack" } }) end
        if act == "stabL" then inp = C.sched({ { 1, 99, "down" }, { 6, 6, "attack" } }) end
        if act == "jumpM" then inp = C.sched({ { 1, 99, "right" }, { 1, 1, "jump" }, { 8, 8, "attack" } }) end
        if act == "jumpL" then inp = C.sched({ { 1, 99, "right+down" }, { 1, 1, "jump" }, { 8, 8, "attack" } }) end
        if act == "throw" then inp = C.sched({ { 1, 1, "down+jump" }, { 1, 99, "right" }, { 3, 19, "attack" } }) end
        if act == "fleche" then inp = C.sched({ { 1, 1, "down+jump" }, { 1, 99, "right" }, { 3, 3, "attack" } }) end
        local r = C.trial(150, inp, g, { tail = 30 })
        row[#row + 1] = ("%s/%s=%s%s%s"):format(act, g == "" and "M" or g, C.oc(r), lab.p(0).y > 150 and "f0" or "", lab.p(1).y > 150 and "f1" or "")
      end
    end
    lab.note(("E3 platform %d: %s"):format(w, table.concat(row, " ")))
  end
end
