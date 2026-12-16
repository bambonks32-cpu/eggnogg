local C = {}
local ffi = require("ffi")
local STATES = { [0x428550]="stance", [0x428ab0]="run", [0x428f80]="jump", [0x4262b0]="duck", [0x41e4a0]="punch",
  [0x424680]="kick", [0x4272f0]="stab", [0x427000]="throw", [0x427ca0]="stun", [0x41f5f0]="dead", [0x421d50]="eggnogg", [0x41dea0]="nothing" }
function C.st(lab, i)
  local v = lab.peek(i, 0x158, "u32")
  return STATES[v] or string.format("%x", v)
end
function C.f(v) return string.format("%.2f", v) end
function C.pos(lab, i) local p = lab.p(i) return string.format("(%.2f,%.2f)", p.x, p.y) end
function C.trace(lab, n, in0, in1, i, opts)
  local tr = {}
  opts = opts or {}
  lab.run(n, in0, in1, { log = opts.log or false, events = opts.events, each = function(t, L)
    if opts.each then opts.each(t, L) end
    local p = L.p(i)
    tr[#tr+1] = { x = p.x, y = p.y, vx = p.vx, vy = p.vy, st = C.st(L, i), solid = L.solid(p.x, p.y), dead = p.dead, col = p.col }
  end, stop = opts.stop })
  return tr
end
function C.count_things(lab)
  local n = {}
  for _, t in ipairs(lab.things()) do n[t.type] = (n[t.type] or 0) + 1 end
  return n
end
function C.slots(lab)
  local used = 0
  for s = 0, 15 do
    local a = 0x542080 + s * 0x15C
    if lab.peek(a, 0, "u8") ~= 0 then used = used + 1 end
  end
  return used
end
-- runtime tiles (world pixels). id: 1 wall, 2 floor(top surface), 20 empty
local mct = ffi.cast("uint8_t*(__cdecl*)(float,float)", 0x434b30)
C.mct = mct
function C.tile(x, y, id) local p = mct(x, y); if p ~= nil then p[0] = id end end
function C.tid(x, y) local p = mct(x, y); if p ~= nil then return p[0] end return -1 end
-- room-relative: room r (0-based), column c 0..32, row 0..11
function C.rt(r, c, row, id) C.tile(r * 528 + 16 * c + 8, 16 * row + 8, id) end
function C.rid(r, c, row) return C.tid(r * 528 + 16 * c + 8, 16 * row + 8) end
function C.rbox(r, c0, c1, r0, r1, id) for c = c0, c1 do for row = r0, r1 do C.rt(r, c, row, id) end end end
function C.cx(r, c) return r * 528 + 16 * c + 8 end   -- column centre x
-- print room as tile ids (one char per tile)
local CH = { [1]="#", [2]="=", [20]=" ", [0]="." }
function C.dumproom(lab, r, rows)
  for row = 0, (rows or 12) - 1 do
    local l = {}
    for c = 0, 32 do
      local id = C.rid(r, c, row)
      l[#l + 1] = CH[id] or (id < 10 and tostring(id) or string.char(55 + id))
    end
    lab.note(("r%d row%02d |%s|"):format(r, row, table.concat(l)))
  end
end
-- watch deaths/respawns of player i during a run; returns list of events
function C.watch(lab, n, in0, in1, opts)
  opts = opts or {}
  local ev = {}
  local was = { lab.p(0).dead, lab.p(1).dead }
  lab.run(n, in0, in1, { log = false, each = function(t, L)
    if opts.each then opts.each(t, L) end
    for i = 0, 1 do
      local p = L.p(i)
      if p.dead ~= was[i + 1] then
        ev[#ev + 1] = { t = t, i = i, dead = p.dead, x = p.x, y = p.y, leader = L.leader() }
        was[i + 1] = p.dead
      end
    end
  end, stop = opts.stop })
  return ev
end
function C.evs(ev)
  local l = {}
  for _, e in ipairs(ev) do l[#l + 1] = ("t%d p%d %s @%.0f,%.0f L%s"):format(e.t, e.i, e.dead and "DIE" or "UP", e.x, e.y, tostring(e.leader)) end
  return table.concat(l, " ")
end
return C
