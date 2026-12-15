-- MAP=maps/hzE. Hanging spikes: tunnel n (clearance 16n px): n1 cols 1-5 (x544-624, underside 128), n2 cols 7-11
-- (640-720, 112), n3 cols 21-25 (864-944, 96), n4 cols 27-31 (960-1040, 80). Mines at cols 3, 9, 23, 29.
return function(lab)
  local C = lab.include("common")
  local FL = 143.85
  local T = { { c0 = 1, c1 = 5, mine = 3 }, { c0 = 7, c1 = 11, mine = 9 }, { c0 = 21, c1 = 25, mine = 23 }, { c0 = 27, c1 = 31, mine = 29 } }
  local function frz() lab.poke(1, 0x0D, "i8", 120) end
  local function base(keepmine)
    lab.reset() lab.place(1, { x = 1045, facing = -1 })
    for _, t in ipairs(T) do if t.mine ~= keepmine then C.set(t.mine, 9, C.SOLID) end end
  end
  local function go(n, inp)
    local r = { miny = 999 }
    lab.run(n, inp, nil, { log = false, each = function(t)
      local p = lab.p(0)
      if not r.dead and p.dead then r.dead = t r.dx = p.x r.dy = FL - p.y end
      if p.y < r.miny then r.miny = p.y end
    end, stop = function() return r.dead ~= nil end })
    r.h = FL - r.miny
    return r
  end
  local function cell(r) return r.dead and ("D%.0f"):format(r.dy) or ("ok%.0f"):format(r.h) end
  for n, tt in ipairs(T) do if n <= 2 then
    local x0, x1 = C.tx(tt.c0), C.tx(tt.c1 + 1)
    lab.section(("tunnel n=%d (clearance %d px) x %d..%d"):format(n, 16 * n, x0, x1))
    local s = {}
    -- run under at full speed (start 100 px left when possible, else from right)
    base() lab.place(0, { x = (n <= 2) and (x1 + 100) or (x0 - 100), facing = 1, sword = false, from_y = 120 }) lab.run(20, nil, nil, { log = false, each = nil })
    s[#s + 1] = "run under:" .. cell(go(120, n <= 2 and "left" or "right"))
    base() lab.place(0, { x = x0 + 30, facing = 1, sword = false, from_y = 120 }) lab.run(20, nil, nil, { log = false, each = nil })
    s[#s + 1] = "standing jump:" .. cell(go(60, { { 1, 1, "jump" } }))
    base() lab.place(0, { x = x0 + 30, facing = 1, sword = false, from_y = 120 }) lab.run(20, nil, nil, { log = false, each = nil })
    s[#s + 1] = "slide/duck under: n/a(feet-only)"
    lab.note(table.concat(s, " | "))
    -- running jump takeoff sweep relative to tunnel start, approach full speed from the side
    local cells = {}
    for off = -70, 90, 10 do
      base()
      local fromleft = (n >= 3)
      local edge = fromleft and x0 or x1
      lab.place(0, { x = fromleft and (edge - 200) or (edge + 200), facing = fromleft and 1 or -1, sword = false, from_y = 120 })
      lab.run(20, nil, nil, { log = false, each = nil })
      local dir = fromleft and "right" or "left"
      local tx = fromleft and (edge + off) or (edge - off)
      local r = go(200, function(t, L) local p = L.p(0)
        local past = fromleft and p.x >= tx or p.x <= tx
        if past and not L.__j then L.__j = true return dir .. "+jump" end return dir end)
      lab.__j = nil
      cells[#cells + 1] = ("%+d:%s"):format(off, cell(r))
    end
    lab.note("running jump, takeoff at tunnel mouth + off (D<feet height at death>): " .. table.concat(cells, " "))
    -- mine jump under the tunnel: stand on the mine after the trigger, jump k before the blast
    local mc = {}
    for _, k in ipairs({ 8, 10, 11, 12 }) do
      base(tt.mine) lab.place(0, { x = 700, facing = 1, sword = false, from_y = 120 })
      if n == 2 then lab.place(0, { x = 800, facing = 1, sword = false }) end
      lab.run(20, nil, nil, { log = false, each = nil })
      C.trigger(C.tx(tt.mine) + 8, 150)
      lab.place(0, { x = C.tx(tt.mine) + 8, y = FL, vx = 0, vy = 0, facing = 1 })
      mc[#mc + 1] = ("k%d:%s"):format(k, cell(go(100, { { 45 - k, 45 - k, "jump" } })))
    end
    lab.note("mine jump on the tunnel mine: " .. table.concat(mc, " "))
    -- mine push band hop under the tunnel (stand at mine + 26)
    base(tt.mine) lab.place(0, { x = C.tx(tt.mine) + 8 + 26, facing = 1, sword = false, from_y = 120 }) lab.run(20, nil, nil, { log = false, each = nil })
    C.trigger(C.tx(tt.mine) + 8, 150)
    lab.note("push-band hop under the tunnel: " .. cell(go(80, nil)))
    -- wall next to the spikes: wall in the column after the tunnel, full height; jump + wall jumps under the spikes
    local wc = {}
    for _, th in ipairs({ -2.0, -1.0, 0.0, 1.0 }) do
      base()
      local wc_col = tt.c1 + 1
      if wc_col <= 32 then C.box(wc_col, 2, wc_col, 8, C.SOLID) end
      lab.place(0, { x = C.tx(wc_col) - 7, facing = 1, sword = false, from_y = 120 }) lab.run(20, nil, nil, { log = false, each = nil })
      local presses, prev = 0, false
      local r = go(120, function(t, L)
        local p = L.p(0) local press = false
        if t == 1 then press = true
        elseif presses >= 1 and presses <= 3 and not prev and not p.grounded and p.vy >= th then press = true end
        if press then presses = presses + 1 end prev = press
        return press and "right+jump" or "right" end)
      wc[#wc + 1] = ("th%.0f:%s"):format(th, cell(r))
    end
    lab.note("wall jumps against a wall at the tunnel end: " .. table.concat(wc, " "))
  end end
end
