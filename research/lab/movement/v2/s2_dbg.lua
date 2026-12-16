return function(lab)
local C = lab.include("common"); C.init(lab)
local P, note, sec = C.P, lab.note, lab.section
local function flat() C.box(0, 2, 32, 11, false); C.box(0, 9, 32, 11, true) end
local OX = 840
local function short2(r) return ("%s x%.1f y%.1f vx%.2f vy%.2f c%02x | o %s x%.1f y%.1f vx%.2f c%02x"):format(r.st, r.x, r.y, r.vx, r.vy, r.col, r.o and r.o.st or "-", r.o and r.o.x or 0, r.o and r.o.y or 0, r.o and r.o.vx or 0, r.o and r.o.col or 0) end
sec("dbg F5 bounce X52")
C.BUILD = flat
C.setup{ x = 560, y = C.FLOOR, sword = false, opp = { x = OX, y = C.FLOOR, facing = 1, sword = false } }
C.rec_o = true
local jt
local r = C.trace(160, function(t, p) if not jt and p.x >= OX - 52 then jt = t; return "right+jump" end; return "right" end)

sec("dbg F2 armed jumper X32 vs unarmed away")
C.setup{ x = 560, y = C.FLOOR, sword = true, opp = { x = OX, y = C.FLOOR, facing = 1, sword = false } }
jt = nil
r = C.trace(220, function(t, p) if not jt and p.x >= OX - 32 then jt = t; return "right+jump" end; return "right" end)
for t = jt - 4, math.min(#r, jt + 50), 3 do note(t .. " " .. short2(r[t])) end
sec("dbg F1 unarmed runner vs unarmed")
C.setup{ x = 600, y = C.FLOOR, sword = false, opp = { x = OX, y = C.FLOOR, facing = -1, sword = false } }
r = C.trace(140, function() return "right" end)
for t = 80, 140, 4 do note(t .. " " .. short2(r[t])) end
sec("dbg corpse")
C.setup{ x = 600, y = C.FLOOR, sword = false, opp = { x = OX, y = C.FLOOR, facing = -1, sword = false } }
lab.kill(1)
for k = 1, 3 do lab.run(10, nil, nil, { log = false }); for _, th in ipairs(lab.things()) do note(("t+%d thing slot %d type %d x %.1f y %.1f st %s"):format(k * 10, th.slot, th.type, th.x, th.y, tostring(th.state))) end end
note(("p1 now x %.1f y %.1f dead %s st %s"):format(P(1).x, P(1).y, tostring(P(1).dead), P(1).st))
sec("dbg E3 stairs depth1")
C.BUILD = function() flat(); for s = 0, 3 do local c = 20 + s; C.box(c, 8 - s, 32, 8, true) end end
C.setup{ x = 560, y = C.FLOOR, sword = false }
local faces = {848, 864, 880, 896}
r = C.trace(320, function(t, p)
  local nf; for _, f in ipairs(faces) do if f > p.x + 0.01 then nf = f; break end end
  if nf and nf - p.x <= 24 and p.col % 2 == 1 then return "right+jump" end
  return "right" end)
for t = 105, 200, 3 do note(t .. " " .. C.short(r[t])) end
end
