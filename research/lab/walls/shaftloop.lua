-- infinite-climb search: stab (armed) / kick (unarmed) resets the wall-jump counter. Map: blankarmed.
-- Shaft of width w tiles: left wall cols 14-15, interior cols 16..15+w, right wall cols 16+w..17+w, 19 tiles high.
return function(lab)
  local C = lab.include("common")
  local FL = C.FLOOR - 0.15
  local function shaft(w) return function()
    if w > 0 then C.box(14, 15, 3, 21); C.box(16 + w, 17 + w, 3, 21) else C.box(14, 15, 3, 21) end
  end end
  -- reactive policy. mode "every": attack kA ticks after every wall jump. mode "after3": attack kA ticks after the 3rd.
  -- mode "afterN" with N in opts.n. jump: press jump every other tick whenever in the jump state (buffer fires it).
  local function loop(w, armed, mode, kA, n, T, holdmode)
    local x0 = w > 0 and (C.cx(16) + 1) or (C.cx(16) + 1)
    C.setup(lab, x0, { draw = shaft(w), sword = armed, facing = 1 })
    local lastwj, wjc, atkat = -100, 0, -1
    local nwj, natk, landed = 0, 0, 0
    local hist, maxh, maxt = {}, 0, 0
    local hdir = "left"
    local rec = C.trace(lab, T, function(t, lab)
      local p = C.S(lab, 0)
      if p.wj > wjc and not p.grounded and p.st == "jump" then nwj = nwj + 1; lastwj = t - 1
        local trig = (mode == "every") or (p.wj >= n)
        if trig then atkat = t - 1 + kA end
      end
      wjc = p.wj
      local b = {}
      if t == 1 then b[#b + 1] = "jump" end
      if t == atkat then b[#b + 1] = "attack"; natk = natk + 1 end
      if t > 1 and t % 2 == 0 and t ~= atkat then b[#b + 1] = "jump" end
      -- hold toward the wall we are flying to (sign of vx), else keep the last
      if p.vx > 0.05 then hdir = "right" elseif p.vx < -0.05 then hdir = "left" end
      if holdmode == "none" then hdir = "" end
      if w == 0 then hdir = "left" end
      b[#b + 1] = hdir
      return table.concat(b, "+")
    end)
    for t = 1, T do
      local h = FL - rec[t].y
      if h > maxh then maxh, maxt = h, t end
      if t > 2 and rec[t].grounded and not rec[t - 1].grounded then landed = landed + 1 end
      if t % 150 == 0 then hist[#hist + 1] = ("%d:%.0f"):format(t, h) end
    end
    return maxh, maxt, nwj, natk, landed, table.concat(hist, " "), rec
  end
  lab.section("A loop table: max height (tick) / wall jumps / attacks / landings")
  for _, armed in ipairs({ true, false }) do
    for _, mode in ipairs({ "every", "after1", "after2", "after3" }) do
      local n = tonumber(mode:sub(-1)) or 1
      lab.table(("armed=%s mode=%s: max h @t /wj/atk/land | h at 150..900"):format(tostring(armed), mode), { 0, 1, 2, 3, 4 }, { 1, 2, 4, 6, 9, 12 }, function(w, kA)
        local mh, mt, nwj, natk, landed, hist = loop(w, armed, mode, kA, n, 900)
        return ("%.0f@%d/%d/%d/%d | %s"):format(mh, mt, nwj, natk, landed, hist)
      end, { corner = "w\\kA" })
    end
  end
end
