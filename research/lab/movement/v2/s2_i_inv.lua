-- s2_i: inventions: attacks off ledges as long-reach / fast-fall tools; gap crossing with them
return function(lab)
local C = lab.include("common"); C.init(lab)
local P, note, sec, f2, f3 = C.P, lab.note, lab.section, C.f2, C.f3
local EDGE = 784
local function geo(h) return function()
  C.box(0, 1, 32, 11, false); C.box(0, 0, 32, 0, true); C.box(0, 11, 32, 11, true); C.box(0, 11 - h, 15, 11, true) end end
local function top(h) return 16 * (11 - h) - 0.15 end

sec("I1 off a ledge of h tiles from a full run: plain run-off vs running kick / fleche / stab started X px before the edge; landing dx from the edge and air ticks")
for _, h in ipairs({1, 2, 3, 5, 8}) do
  C.BUILD = geo(h)
  local out = {}
  for _, m in ipairs({ {"run", false, nil, 0}, {"run_armed", true, nil, 0}, {"kick0", false, "attack", 0}, {"kick8", false, "attack", 8}, {"kick16", false, "attack", 16},
      {"fleche0", true, "attack", 0}, {"fleche12", true, "attack", 12}, {"fleche20", true, "attack", 20}, {"stab0", true, "stab", 0} }) do
    local name, sw, act, X = m[1], m[2], m[3], m[4]
    C.setup{ x = 560, y = top(h), sword = sw }
    local pt
    local r = C.trace(300, function(t, p)
      if act and not pt and p.x >= EDGE - X then pt = t; return act == "stab" and "attack" or "right+attack" end
      return (act == "stab" and pt) and "" or "right" end)
    local lv = C.leave(r); local ld = lv and C.land(r, lv)
    out[#out+1] = ("%s:%s"):format(name, ld and ("%.1f/%dt"):format(r[ld].x - EDGE, ld - lv) or "-")
  end
  note(("h%d: %s"):format(h, table.concat(out, " ")))
end

sec("I2 bottomless pit of w tiles at x 848 (floor row 9): cross with a running jump, a running kick, a fleche, a slide-off coyote? success table over X (px before the lip when the action is pressed)")
for _, w in ipairs({3, 4, 5}) do
  C.BUILD = function() C.box(0, 2, 32, 11, false); C.box(0, 9, 32, 11, true); C.box(20, 9, 19 + w, 11, false) end
  local FAR = 848 + 16 * w
  for _, m in ipairs({ {"jump", false, "right+jump"}, {"kick", false, "right+attack"}, {"fleche", true, "right+attack"}, {"kick_then_jump", false, "right+attack"} }) do
    local s = {}
    for X = -12, 40, 4 do
      C.setup{ x = 560, y = C.FLOOR, sword = m[2] }
      local pt, lv
      local r = C.trace(260, function(t, p)
        if not lv and p.col % 2 == 0 then lv = t end
        if not pt and p.x >= 848 - X then pt = t; return m[3] end
        if m[1] == "kick_then_jump" and lv and t == lv + 1 then return "right+jump" end
        return "right" end, function(t, p) return (p.col % 2 == 1 and p.x > FAR) or p.y > 200 or p.dead end)
      local fin = r[#r]
      s[#s+1] = (fin.col % 2 == 1 and fin.x > FAR and not fin.dead) and "Y" or "."
    end
    note(("w%d %-14s X -12..40 step 4: %s"):format(w, m[1], table.concat(s)))
  end
end
end
