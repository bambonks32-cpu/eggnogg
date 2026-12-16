-- s2_g_h: input leniency, pivots, air facing, edge cancels, cling re-grab, stutter, air-time cuts, body off a ledge, stairs search
return function(lab)
local C = lab.include("common"); C.init(lab)
local P, note, sec, f2, f3 = C.P, lab.note, lab.section, C.f2, C.f3
math.randomseed(99)
local function flat() C.box(0, 2, 32, 11, false); C.box(0, 9, 32, 11, true) end
C.BUILD = flat

sec("E3b stairs of 1-tile steps, 1 and 4 tiles deep: random search of hop patterns (hold right r ticks after each hop, jump on landing or at X before a face)")
for _, dd in ipairs({1, 4}) do
  local faces = {}
  for s = 0, 3 do faces[s + 1] = C.tx(18 + s * dd) end
  C.BUILD = function() flat(); for s = 0, 3 do local c = 18 + s * dd; C.box(c, 8 - s, 32, 8, true) end end
  local GOAL = faces[4] + 24
  local best, bp, nok = 1e9, nil, 0
  for trial = 1, 300 do
    local prm = { X = math.random(0, 50), r = math.random(2, 40), buf = math.random() < 0.5, nr = math.random(0, 12) }
    C.setup{ x = 560, y = C.FLOOR, sword = false }
    local hopt = -100
    local r = C.trace(320, function(t, p)
      local nf; for _, f in ipairs(faces) do if f > p.x + 0.01 then nf = f; break end end
      local airt = t - hopt
      local dir = "right"
      if hopt > 0 and airt > prm.r and airt <= prm.r + prm.nr then dir = "" end
      if p.col % 2 == 1 and nf and nf - p.x <= prm.X then hopt = t; return C.btn(dir, "jump") end
      if prm.buf and p.col % 2 == 0 and nf and t % 2 == 0 then return C.btn(dir, "jump") end
      return dir end, function(t, p) return p.x >= GOAL and p.col % 2 == 1 end)
    local fin = r[#r]
    if fin.x >= GOAL and fin.y < C.FLOOR - 63 then nok = nok + 1; if #r < best then best = #r; bp = prm end end
  end
  -- reference: flat run to GOAL
  C.BUILD = flat; C.setup{ x = 560, y = C.FLOOR, sword = false }
  local rf = C.trace(320, function() return "right" end)
  note(("depth %d: %d/300 ok, best %s ticks (X%s r%s nr%s buf %s); flat run to x %d: %s"):format(dd, nok, best < 1e9 and best or "-", bp and bp.X or "-", bp and bp.r or "-", bp and bp.nr or "-", bp and tostring(bp.buf) or "-", GOAL, tostring((C.run_to(rf, GOAL)))))
end
end
