-- MAP=maps/hzD (mine col 20 cx 856 only). T1: real throws lighting the mine from distance L, by throw type and aim.
-- T2: dummy near the mine killed by a thrown-lit mine. T3: blast-launched lying sword as a projectile vs a dummy.
return function(lab)
  local C = lab.include("common")
  local CX, FL = 856, 143.85
  local function frz() lab.poke(1, 0x0D, "i8", 120) end
  local function base(armed1)
    lab.reset()
    C.set(22, 9, C.SOLID) C.set(24, 9, C.SOLID)
  end
  -- throw kinds: run = run then hold attack; jump = standing jump + attack from air tick 1; runjump = run, jump, attack
  local function throw(L, aim, kind, dummy)
    base()
    if dummy then lab.place(1, { x = CX + dummy, facing = -1, sword = false }) else C.park(lab, 1) end
    lab.place(0, { x = CX - L, facing = 1, sword = true })
    lab.run(20, nil, nil, { log = false, each = function() if not dummy then frz() end end })
    local a = aim ~= "none" and ("+" .. aim) or ""
    local inp
    if kind == "run" then inp = function(t) if t <= 30 then return "right+attack" .. (t >= 10 and a or "") end end
    elseif kind == "stand" then inp = function(t) if t == 1 then return "right" end if t <= 30 then return "right+attack" .. (t >= 11 and a or "") end end
    elseif kind == "jump" then inp = function(t) if t == 1 then return "jump" end if t <= 30 then return "attack" .. (t >= 12 and a or "") end end
    elseif kind == "runjump" then inp = function(t) if t < 20 then return "right" end if t == 20 then return "right+jump" end if t <= 50 then return "right+attack" .. (t >= 31 and a or "") end end end
    local r = {}
    lab.run(260, inp, nil, { log = false, each = function(t)
      if not dummy then frz() end
      if not r.rel and C.thing(lab, 2) then r.rel = t local s = C.thing(lab, 2) r.rx = s.x end
      if not r.lit and C.thing(lab, 4) then r.lit = t local s = C.thing(lab, 2) r.sx = s and s.x end
      if r.lit and not r.blast and not C.thing(lab, 4) then r.blast = t end
      if dummy and not r.ddead and lab.p(1).dead then r.ddead = t end
      if not r.pdead and lab.p(0).dead then r.pdead = t end
    end, stop = function(t) return r.blast and t > r.blast + 5 end })
    return r
  end
  lab.section("T1 throw lights mine")
  for _, kind in ipairs({ "run", "stand", "jump", "runjump" }) do
    for _, aim in ipairs({ "none", "up", "down" }) do
      local cells = {}
      for L = 20, 320, 10 do
        if CX - L >= 536 then
          local r = throw(L, aim, kind)
          cells[#cells + 1] = r.lit and ("L%d:%d+%d"):format(L, r.rel or -1, r.lit - (r.rel or 0)) or ("L%d:-"):format(L)
          if r.pdead then cells[#cells] = cells[#cells] .. "(selfdead)" end
        end
      end
      lab.note(("%s/%s (release tick + ticks to lighting; blast = lighting+44): %s"):format(kind, aim, table.concat(cells, " ")))
    end
  end
  lab.section("T2 dummy near the mine")
  -- choose throw configs from T1 that light it; dummy unarmed idle at CX+dx
  for _, cfg in ipairs({ { 120, "down", "run" }, { 200, "none", "run" }, { 100, "none", "jump" } }) do
    local cells = {}
    for dx = -40, 40, 4 do
      local r = throw(cfg[1], cfg[2], cfg[3], dx)
      local s
      if not r.lit then s = "nolit" elseif r.ddead and r.blast and math.abs(r.ddead - r.blast) <= 1 then s = "BLAST"
      elseif r.ddead then s = ("sword@%d"):format(r.ddead) else s = "alive" end
      cells[#cells + 1] = ("dx%d:%s"):format(dx, s)
    end
    lab.note(("throw %s L=%d aim %s, dummy at mine+dx: %s"):format(cfg[3], cfg[1], cfg[2], table.concat(cells, " ")))
  end
  lab.section("T3 launcher")
  -- lying sword at CX+sx (rest y 150), mine triggered; dummy unarmed (or armed guarding) standing at x = CX + D (D>0) facing left
  for _, armed in ipairs({ false, true }) do
    local rows = {}
    for _, sx in ipairs({ 1, 2, 4, 6, 8, 10, 12, 16, 20, 24, 28 }) do
      local cells = {}
      for _, D in ipairs({ 40, 60, 80, 100, 120, 140, 160, 180 }) do
        base()
        lab.place(1, { x = CX + D, facing = -1, sword = armed })
        lab.place(0, { x = 560, facing = 1, sword = false })
        lab.run(10, nil, nil, { log = false })
        lab.spawn_sword(CX + sx, 150, 0, 0, -1)
        lab.run(10, nil, nil, { log = false })
        C.trigger(CX, 150)
        local dd
        lab.run(200, nil, nil, { log = false, each = function(t) if not dd and lab.p(1).dead then dd = t end end, stop = function() return dd ~= nil end })
        cells[#cells + 1] = dd and ("K%d"):format(dd - 45) or "."
      end
      rows[#rows + 1] = ("sword +%d: %s"):format(sx, table.concat(cells, " "))
    end
    lab.note(("launcher, dummy %s at D=40,60,...,180 (K<ticks after blast>, . = alive):"):format(armed and "armed (idle guard)" or "unarmed"))
    for _, r in ipairs(rows) do lab.note("  " .. r) end
  end
end
