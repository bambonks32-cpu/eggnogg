-- t3: aim and launch vectors, trajectories (map open, floor y=160)
local function setup(lab, x)
  lab.reset()
  lab.place(0, { x = x or 560, facing = 1, sword = true })
  lab.place(1, { x = 1030, facing = -1, sword = true })
  lab.run(10, nil, nil, { log = false, each = function() god(lab, 1) end })
end
local function exp(lab, label, n, in0, extra)
  local tr = tracker(lab)
  local aseq = {}
  local relA
  lab.run(n, in0, nil, { log = false, each = chain(tr.each, function(t, lab)
    god(lab, 1)
    if not tr.ptr then aseq[#aseq + 1] = F("%.1f", lab.peek(0, 0xB8, "f32")) end
    if tr.ptr and not relA then relA = lab.peek(tr.ptr, 0xB8, "f32") end
  end) })
  lab.note(F("%s | swordangle=%s | %s", label, tostring(relA and F("%.2f", relA)), tr.ptr and tr.summary() or "NO THROW"))
  if extra then lab.note("   a-seq " .. table.concat(aseq, ",", math.max(1, #aseq - 16))) end
  return tr
end

return function(lab)
  -- B1 partial aim: running throw, run 20, press attack at 21 (k=0), release on k=15
  for _, dir in ipairs({ "up", "down" }) do
    for s = 0, 15 do
      setup(lab)
      exp(lab, F("B1 %s held k=%d..14", dir, s), 60, { {1, 60, "right"}, {21, 40, "attack"}, {21 + s, 35, dir} }, true)
    end
    for e = 0, 14 do
      setup(lab)
      exp(lab, F("B1 %s held k=0..%d", dir, e), 60, { {1, 60, "right"}, {21, 40, "attack"}, {21, 21 + e, dir} }, true)
    end
    setup(lab)
    exp(lab, F("B1 %s pre-held during run ticks 1..20 only", dir), 60, { {1, 60, "right"}, {21, 40, "attack"}, {1, 20, dir} }, true)
    setup(lab)
    exp(lab, F("B1 %s held after release k=15..30", dir), 60, { {1, 60, "right"}, {21, 40, "attack"}, {36, 51, dir} }, true)
  end
  -- B1c: stance guard high/low before the throw (hold up in stance 20 ticks, then right 1 tick then attack)
  for _, dir in ipairs({ "up", "down" }) do
    setup(lab)
    exp(lab, F("B1c stance %s 20 ticks then right+attack (aim released)", dir), 60, { {1, 20, dir}, {20, 60, "right"}, {21, 40, "attack"} }, true)
  end
  -- B2 trajectories
  local aims = {
    { "neutral", nil }, { "up", "up" }, { "down", "down" },
    { "up1", { 14, 14 } }, { "up2", { 13, 14 } }, { "up3", { 12, 14 } }, { "down1", { 14, 14 } }, { "down2", { 13, 14 } },
  }
  local function aimseg(press, aim)
    local nm, a = aim[1], aim[2]
    if not a then return nil end
    local d = nm:find("up") and "up" or "down"
    if type(a) == "string" then return { press, press + 14, d } end
    return { press + a[1], press + a[2], d }
  end
  local sits = {
    -- name, start x, inputs builder(press) returns segments, press tick
    { "stand", 560, function(p) return { {p - 1, p + 40, "right"} } end, 12 },
    { "run60", 560, function(p) return { {1, p + 40, "right"} } end, 61 },
    { "standjump-top", 560, function(p) return { {1, 1, "jump"}, {p - 1, p + 40, "right"} } end, 3 },
    { "runjump", 560, function(p) return { {1, p + 40, "right"}, {40, 40, "jump"} } end, 42 },
    { "back-run40", 760, function(p) return { {1, p - 1, "left"}, {p, p + 40, "right"} } end, 41 },
  }
  for _, sit in ipairs(sits) do
    for _, aim in ipairs(aims) do
      setup(lab, sit[2])
      if sit[1]:find("back") then lab.place(1, { x = 1030, facing = -1 }) end
      local p = sit[4]
      local segs = sit[3](p)
      segs[#segs + 1] = { p, p + 20, "attack" }
      local as = aimseg(p, aim)
      if as then segs[#segs + 1] = as end
      local tr = exp(lab, F("B2 %s aim=%s press=%d", sit[1], aim[1], p), 260, segs)
    end
  end
  -- jump timing sweep: standing jump, attack at tick p (release at p+15), neutral and up
  for _, aim in ipairs({ "neutral", "up" }) do
    for p = 2, 22, 2 do
      setup(lab)
      local segs = { {1, 1, "jump"}, {p, p + 20, "attack"} }
      if aim == "up" then segs[#segs + 1] = { p, p + 14, "up" } end
      exp(lab, F("B3 standjump %s press=%d", aim, p), 260, segs)
    end
  end
end
