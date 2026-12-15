-- MAP=maps/hzA. Real thrown swords lighting the floor mine at 664 (tile 656..672) from distance L.
return function(lab)
  local C = lab.include("common")
  local function throw(L, aim, kind)
    lab.reset()
    lab.place(1, { x = 1010, facing = -1 })
    lab.place(0, { x = 664 - L, facing = 1 })
    lab.run(2, nil, nil, { log = false })
    local inp
    local a = aim ~= "none" and ("+" .. aim) or ""
    if kind == "run" then
      inp = { { 1, 25, "right" .. a }, { 1, 25, "attack" } }
    elseif kind == "jump" then
      inp = { { 1, 25, "right" .. a }, { 1, 1, "jump" }, { 2, 25, "attack" } }
    elseif kind == "still" then -- facing right, attack held with aim but no direction: stab? (control)
      inp = { { 1, 25, "attack" .. a } }
    end
    local rel, lit, sp, bounces = nil, nil, nil, {}
    local prevvy
    lab.run(200, inp, nil, { log = false, each = function(t)
      local s = C.thing(lab, 2)
      if s and not rel then rel = t sp = s.ptr end
      if sp then
        local q for _, th in ipairs(lab.things()) do if th.ptr == sp then q = th end end
        if q then
          if prevvy and prevvy > 0.3 and q.vy < 0 then bounces[#bounces + 1] = ("%.0f"):format(q.x) end
          prevvy = q.vy
        end
      end
      if not lit and C.thing(lab, 4) then lit = t end
    end })
    return rel, lit, bounces
  end
  for _, kind in ipairs({ "run", "jump" }) do
    for _, aim in ipairs({ "none", "up", "down" }) do
      lab.section(("throw %s aim %s"):format(kind, aim))
      for L = 20, 320, 10 do
        local rel, lit, b = throw(L, aim, kind)
        lab.note(("%s %-4s L=%3d: released t=%s lit t=%s (blast t=%s) bounces at x %s"):format(kind, aim, L, tostring(rel), tostring(lit), lit and tostring(lit + 44) or "-", table.concat(b, ",")))
      end
    end
  end
end
