-- a13: (A) air kick dive: vy grows past the 3.14 cap; does a fast kick pass through the target?
-- (B) corpse: where is it, can you bounce on it; (C) bounce resets the wall-jump count: climb higher off a head
-- map: maps/blank24
return function(lab)
  local G, C, A = lab.include("common3").setup(lab)
  local FY = G.FY
  ------------------------------------------------------------------ A
  lab.section("A kick dive")
  for _, vic in ipairs({ "una", "mid", "hi", "duck" }) do
    for _, dx in ipairs({ 4, 8, 12, 16 }) do
      local cells = {}
      for _, hh in ipairs({ 40, 80, 120, 160, 200 }) do
        for _, before in ipairs({ 4, 8, 12, 16, 24, 32, 40 }) do
          -- press the kick when the feet are 'before' ticks of free fall above the victim's head (approx by dry run)
          lab.reset()
          local pre1, in1 = A.def(vic)
          lab.place(1, { x = 800, facing = -1, sword = vic ~= "una" })
          lab.place(0, { x = 600, facing = 1, sword = false })
          G.run(30, nil, pre1)
          lab.place(0, { x = 800 - dx, y = FY - hh, vx = 0, vy = 0, facing = 1, sword = false })
          local base = lab.save()
          local tl
          G.run(120, nil, in1, { stop = function(t) if lab.p(0).y >= FY - 12 then tl = t; return true end end })
          lab.load(base)
          local kt = math.max(1, (tl or 1) - before)
          local vyc
          local c = G.trial(140, function(t) return t == kt and "attack" or "" end, in1, { each = function(t, info)
            if not vyc and (info.h1 or info.l1 or info.sq1 or info.d1 or info.blk) then vyc = lab.p(0).vy end
          end, stop = function(t) return t > kt + 5 and lab.p(0).grounded and t > 60 end })
          cells[#cells + 1] = ("h%d/b%d=%s%s"):format(hh, before, c, vyc and ("@%.1f"):format(vyc) or "")
        end
      end
      lab.note(("A vic=%s dx=%d: %s"):format(vic, dx, table.concat(cells, " ")))
    end
  end
  -- vy at landing for a kick pressed at the top of a fall of h
  for _, hh in ipairs({ 32, 64, 128, 192, 256 }) do
    lab.reset()
    lab.place(1, { x = 1000, sword = false })
    lab.place(0, { x = 700, y = FY - hh, vx = 0, vy = 0, sword = false })
    local vmax, n = 0, 0
    G.run(200, function(t) return t == 2 and "attack" or "" end, nil, { each = function(t) vmax = math.max(vmax, lab.p(0).vy); n = t end, stop = function() return lab.p(0).grounded end })
    lab.note(("A kick from the top of a %d px fall: max vy %.2f, lands t%d (no kick: compare free fall)"):format(hh, vmax, n))
  end
  ------------------------------------------------------------------ B corpse
  lab.section("B corpse")
  lab.reset()
  lab.place(1, { x = 800, facing = -1, sword = false })
  lab.place(0, { x = 600, facing = 1, sword = false })
  G.run(10)
  lab.kill(1)
  for t = 1, 40, 3 do
    G.run(3)
    local s = {}
    for _, th in ipairs(lab.things()) do s[#s + 1] = ("s%d ty%d %.1f,%.1f st%d"):format(th.slot, th.type, th.x, th.y, th.state) end
    lab.note(("B t%d p1 %s x%.1f y%.1f dead=%s | things: %s"):format(t + 2, C.st(1), lab.p(1).x, lab.p(1).y, tostring(lab.p(1).dead), table.concat(s, "; ")))
  end
  -- a corpse made by a sword kill in the fight: p0 stabs p1, then p0 jumps onto the body
  lab.reset()
  lab.place(0, { x = 760, facing = 1, sword = true })
  lab.place(1, { x = 790, facing = -1, sword = false })
  G.run(10)
  G.run(30, { { 1, 1, "attack" } })
  local s = {}
  for _, th in ipairs(lab.things()) do s[#s + 1] = ("s%d ty%d %.1f,%.1f"):format(th.slot, th.type, th.x, th.y) end
  lab.note(("B after stab kill: p1 %s x%.1f y%.1f | %s"):format(C.st(1), lab.p(1).x, lab.p(1).y, table.concat(s, "; ")))
  for _, dx in ipairs({ -8, -4, 0, 4, 8 }) do
    local base = lab.save()
    lab.place(0, { x = lab.p(1).x + dx, y = FY - 40, vx = 0, vy = 0 })
    local b
    local pv = 0
    G.run(40, nil, nil, { each = function(t) local p = lab.p(0); if not b and pv > 0 and p.vy < 0 then b = t end; pv = p.vy end })
    lab.note(("B drop on the dead body dx=%d: bounce=%s"):format(dx, tostring(b)))
    lab.load(base)
  end
  ------------------------------------------------------------------ C bounce + wall jumps
  lab.section("C bounce wall climb")
  local function climbtrial(vic_jump, h0, k1, k2, k3, used)
    lab.reset()
    G.wall(10, 11, 14) -- right face x = 720
    lab.place(1, { x = 727, facing = 1, sword = false })
    lab.place(0, { x = 900, facing = -1, sword = false })
    G.run(10)
    lab.place(0, { x = 727, y = FY - h0, vx = 0, vy = 0, facing = -1 })
    if used then lab.poke(0, 0x90, "u8", 3) end
    local bt, top, wjt = nil, 1e9, {}
    local pv = 0
    local wjc = 0
    G.run(200, function(t)
      if not bt then return "" end
      local s = "left"
      local last = wjt[#wjt] or bt
      local k = ({ k1, k2, k3 })[#wjt + 1]
      if k and t == last + k then s = s .. "+jump" end
      return s
    end, vic_jump and { { vic_jump, vic_jump, "jump" } } or nil, { each = function(t)
      local p = lab.p(0)
      if not bt and pv > 0 and p.vy < 0 then bt = t end
      pv = p.vy
      if bt then top = math.min(top, p.y) end
      local w = C.b(0, 0x90)
      if w > wjc then wjt[#wjt + 1] = t end
      wjc = w
    end })
    return bt, FY - top, wjt
  end
  for _, vj in ipairs({ false, 1, 6, 12, 18 }) do
    for _, h0 in ipairs({ 30, 60 }) do
      local best, bi = -1, ""
      for k1 = 1, 21, 2 do for k2 = 8, 26, 2 do for k3 = 8, 26, 3 do
        local bt, top, wjt = climbtrial(vj, h0, k1, k2, k3, true)
        if bt and top > best then best = top; bi = ("k1=%d k2=%d k3=%d bounce t%d wj %s"):format(k1, k2, k3, bt, table.concat(wjt, ",")) end
      end end end
      lab.note(("C victim jump=%s drop from %d (count was 3): best top %.2f px (%s)"):format(tostring(vj), h0, best, bi))
    end
  end
end
