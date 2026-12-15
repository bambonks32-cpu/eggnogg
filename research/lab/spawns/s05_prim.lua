-- s05: attack primitives against an armed passive victim (what can kill a guarding respawner)
return function(lab)
  local C = lab.include("common")(lab)
  local function killtick(n, in0, in1)
    local dt
    lab.run(n, in0, in1, { log = false, each = function(t)
      if not dt and lab.p(1).dead then dt = t end
    end, stop = function() return dt ~= nil end })
    return dt
  end
  local aims = { { "mid", "" }, { "up", "up" }, { "down", "down" } }
  local guards = { { "gmid", nil }, { "gup", "up" }, { "gdown", "down" } }
  lab.section("A standing stab vs armed victim: gap x aim x guard")
  for _, a in ipairs(aims) do
    for _, g in ipairs(guards) do
      local cells = {}
      for gap = 10, 60, 2 do
        lab.reset()
        lab.place(0, { x = 760, facing = 1, sword = true })
        lab.place(1, { x = 760 + gap, facing = -1, sword = true })
        lab.run(8, a[2] ~= "" and a[2] or nil, g[2], { log = false })
        local in0 = { { 1, 1, a[2] ~= "" and (a[2] .. "+attack") or "attack" } }
        if a[2] ~= "" then in0[2] = { 1, 40, a[2] } end
        local dt = killtick(40, in0, g[2])
        cells[#cells + 1] = dt and tostring(dt) or "."
      end
      lab.note(("A aim=%s %s gaps10..60/2: %s"):format(a[1], g[1], table.concat(cells, " ")))
    end
  end
  lab.section("A2 standing stab vs unarmed victim: gap x aim")
  for _, a in ipairs(aims) do
    local cells = {}
    for gap = 10, 60, 2 do
      lab.reset()
      lab.place(0, { x = 760, facing = 1, sword = true })
      lab.place(1, { x = 760 + gap, facing = -1, sword = false })
      lab.run(8, a[2] ~= "" and a[2] or nil, nil, { log = false })
      local in0 = { { 1, 1, a[2] ~= "" and (a[2] .. "+attack") or "attack" } }
      if a[2] ~= "" then in0[2] = { 1, 40, a[2] } end
      local dt = killtick(40, in0, nil)
      cells[#cells + 1] = dt and tostring(dt) or "."
    end
    lab.note(("A2 aim=%s gaps10..60/2: %s"):format(a[1], table.concat(cells, " ")))
  end
  lab.section("B running fleche (tap attack while running) vs armed mid guard: start distance x aim x tap tick")
  for _, a in ipairs(aims) do
    for _, tap in ipairs({ 1, 4, 8, 12, 16, 20 }) do
      local cells = {}
      for d = 30, 130, 5 do
        lab.reset()
        lab.place(0, { x = 700, facing = 1, sword = true, vx = 2.5 })
        lab.place(1, { x = 700 + d, facing = -1, sword = true })
        lab.run(1, "right", nil, { log = false })
        local hold = a[2] ~= "" and ("right+" .. a[2]) or "right"
        local dt = killtick(60, { { 1, 60, hold }, { tap, tap, "attack" } }, nil)
        cells[#cells + 1] = dt and tostring(dt) or "."
      end
      lab.note(("B aim=%s tap=%d d30..130/5: %s"):format(a[1], tap, table.concat(cells, " ")))
    end
  end
  lab.section("C throw vs armed passive victim: distance x aim")
  for _, a in ipairs(aims) do
    local cells = {}
    for d = 60, 260, 10 do
      lab.reset()
      lab.place(0, { x = 640, facing = 1, sword = true })
      lab.place(1, { x = 640 + d, facing = -1, sword = true })
      lab.run(4, nil, nil, { log = false })
      local hold = a[2] ~= "" and ("right+" .. a[2]) or "right"
      local dt = killtick(120, { { 1, 12, hold }, { 8, 24, hold .. "+attack" } }, nil)
      cells[#cells + 1] = dt and tostring(dt) or "."
    end
    lab.note(("C aim=%s d60..260/10: %s"):format(a[1], table.concat(cells, " ")))
  end
  lab.section("D stab during victim invulnerability: victim inv=k at press; does the stab kill later?")
  for _, k in ipairs({ 0, 2, 4, 6, 8, 10, 15 }) do
    for _, gap in ipairs({ 20, 30 }) do
      lab.reset()
      lab.place(0, { x = 760, facing = 1, sword = true })
      lab.place(1, { x = 760 + gap, facing = -1, sword = false })
      lab.run(8, nil, nil, { log = false })
      lab.poke(1, 0x7C, "i32", k)
      local dt = killtick(40, { { 1, 1, "attack" } }, nil)
      lab.note(("D inv=%d gap=%d -> kill tick %s"):format(k, gap, tostring(dt)))
    end
  end
end
