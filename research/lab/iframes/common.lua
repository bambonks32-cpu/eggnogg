-- shared helpers for the iframes area
local C = {}
local lab

function C.init(l) lab = l end

function C.freeze() return lab.peek(0x542070, 0, "i32") end
function C.inv(i) return lab.peek(i, 0x7C, "i32") end
function C.frz(i) return lab.peek(i, 0x0D, "i8") end
function C.hp(i) return lab.peek(i, 0x9A, "i8") end
function C.ticks() return lab.peek(0x547BA0, 0, "i32") end

-- per-tick snapshot string of the hit-relevant fields
function C.snap(i)
  local p = lab.p(i)
  return ("st%d hp%d inv%d frz%d x%.1f y%.1f"):format(p.state, C.hp(i), C.inv(i), C.frz(i), p.x, p.y)
end

-- run n ticks recording outcome for victim v (and attacker a).
-- returns table: hit (first tick hp dropped), death (first tick state 8), killer_death,
-- fz (list of ticks with global freeze>0)
function C.trial(n, in0, in1, opts)
  opts = opts or {}
  local r = { hp = { [0] = C.hp(0), [1] = C.hp(1) }, d = {}, hit = {}, fz0 = nil, fz1 = nil }
  local prevhp = { [0] = C.hp(0), [1] = C.hp(1) }
  lab.run(n, in0, in1, {
    log = opts.log or false, events = opts.events,
    stop = opts.stop,
    each = function(t, l)
      for i = 0, 1 do
        local h = C.hp(i)
        if h < prevhp[i] and not r.hit[i] then r.hit[i] = t end
        prevhp[i] = h
        if lab.p(i).dead and not r.d[i] then r.d[i] = t end
      end
      local f = C.freeze()
      if f > 0 then r.fz0 = r.fz0 or t; r.fz1 = t end
      if opts.each then opts.each(t, l) end
    end })
  return r
end

function C.out(r)
  return ("hit0=%s hit1=%s dead0=%s dead1=%s frz=%s-%s"):format(
    tostring(r.hit[0]), tostring(r.hit[1]), tostring(r.d[0]), tostring(r.d[1]), tostring(r.fz0), tostring(r.fz1))
end

-- short cell: who died and when
function C.cell(r)
  local a, b = r.d[0], r.d[1]
  if a and b then return ("X%d/%d"):format(a, b) end
  if b then return ("K%d"):format(b) end    -- victim (p1) died
  if a then return ("R%d"):format(a) end    -- p0 died (reverse)
  return "."
end

-- place on the floor under x, searching from y=100 (the lab's place() searches from y=0,
-- which is inside the solid top rows of the arena and drops players from the ceiling)
function C.put(i, x, facing, sword, y)
  lab.place(i, { x = x, from_y = y or 100, facing = facing, sword = sword })
end

-- standard duel setup: p0 at x0 facing right, p1 at x0+gap facing left, settle 10 ticks
function C.duel(gap, sw0, sw1, x0)
  lab.reset()
  x0 = x0 or 760
  C.put(0, x0, 1, sw0)
  C.put(1, x0 + gap, -1, sw1)
  lab.run(10, nil, nil, { log = false })
end

return C
