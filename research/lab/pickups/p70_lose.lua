-- losing a sword: death drop, disarm search, re-arm races
return function(lab)
  local C = lab.include("common")
  local F = C.F
  C.reset(lab)
  local S0 = lab.save()

  -- A. death drop
  lab.section("death drop")
  for seed = 1, 12 do
    lab.load(S0)
    lab.poke(0x496DA0, 0, "u32", seed * 7919)
    lab.poke(0x542074, 0, "u32", seed * 104729)
    lab.place(1, { x = 1000, sword = true })
    local x0 = lab.p(0).x
    local seen = {}
    for _, s in ipairs(C.swords(lab)) do seen[s.ptr] = true end
    lab.kill(0)
    local ptr
    for _, s in ipairs(C.swords(lab)) do if not seen[s.ptr] then ptr = s.ptr end end
    local s0 = ptr and C.sread(lab, ptr)
    local rest_t
    local resp_t, resp_armed
    lab.run(200, nil, nil, { log = false, each = function(t, lab)
      if ptr and not rest_t and lab.peek(ptr, 0x02, "i8") ~= 0 then rest_t = t end
      local p = lab.p(0)
      if not resp_t and not p.dead and t > 2 then resp_t = t; resp_armed = p.sword end
    end })
    local s1 = ptr and C.sread(lab, ptr)
    lab.note(F("seed %d: drop at (%.1f,%.1f) v(%.2f,%.2f) cd %d | rests t%s at x %.1f (dx %+.1f from death x) | respawn t%s armed %s at x %.1f",
      seed, s0.x, s0.y, s0.vx, s0.vy, s0.cd, tostring(rest_t), s1.x, s1.x - x0, tostring(resp_t), tostring(resp_armed), lab.p(0).x))
  end
  -- opponent picks up the death-drop sword: unarmed P1 next to P0 when P0 dies, ducks at tick k
  lab.section("steal death drop")
  local row = {}
  for k = 1, 60, 1 do
    lab.load(S0)
    lab.place(1, { x = 772, sword = false, facing = -1 })
    C.q(lab, 8)
    lab.kill(0)
    local got = C.until_armed(lab, 1, 80, nil, { { k, 80, "down" }, { k, k, "jump" } })
    row[#row + 1] = got and "Y" or "."
  end
  lab.note("P1 unarmed 12 px from P0, P0 dies, P1 duck at k=1..60: " .. table.concat(row))
  row = {}
  for k = 1, 60, 1 do
    lab.load(S0)
    lab.place(1, { x = 772, sword = false, facing = -1 })
    C.q(lab, 8)
    lab.kill(0)
    local got = C.until_armed(lab, 1, 80, nil, { { k, k, "jump" } })
    row[#row + 1] = got and "Y" or "."
  end
  lab.note("same, P1 jumps at k=1..60: " .. table.concat(row))

  -- B. disarm search: unarmed P0 attacks armed P1 (idle), distances and attack types
  lab.section("disarm search")
  local types = {
    punch = function() return { { 1, 1, "attack" } } end,
    walkpunch = function() return { { 1, 3, "right" }, { 3, 3, "attack" } } end,
    run_kick = function() return { { 1, 40, "right" }, { 6, 6, "attack" } } end,
    jump_kick = function() return { { 1, 1, "jump" }, { 1, 30, "right" }, { 8, 8, "attack" } } end,
    jump_kick_late = function() return { { 1, 1, "jump" }, { 1, 30, "right" }, { 16, 16, "attack" } } end,
  }
  local torder = { "punch", "walkpunch", "run_kick", "jump_kick", "jump_kick_late" }
  local found = {}
  for _, ty in ipairs(torder) do
    local s = {}
    for d = 10, 90, 4 do
      lab.load(S0)
      lab.place(0, { x = 700, sword = false, facing = 1 })
      lab.place(1, { x = 700 + d, sword = true, facing = -1 })
      C.q(lab, 10)
      local res = "."
      lab.run(60, types[ty](), nil, { log = false, stop = function(t, lab)
        if lab.p(1).dead then res = "K"; return true end
        if lab.p(0).dead then res = "x"; return true end
        if not lab.p(1).sword then res = "D"; found[#found + 1] = { ty, d, t }; return true end
      end })
      s[#s + 1] = res
    end
    lab.note(F("%-15s d=10..90 step 4: %s", ty, table.concat(s)))
  end
  -- C. for the first few disarms found: trace sword and race for it
  lab.section("after disarm")
  for i = 1, math.min(#found, 4) do
    local ty, d, t = found[i][1], found[i][2], found[i][3]
    lab.load(S0)
    lab.place(0, { x = 700, sword = false, facing = 1 })
    lab.place(1, { x = 700 + d, sword = true, facing = -1 })
    C.q(lab, 10)
    lab.run(t, types[ty](), nil, { log = false })
    local D = lab.save()
    local ptr
    for _, s in ipairs(C.swords(lab)) do ptr = s.ptr end
    local path = {}
    lab.run(80, nil, nil, { log = false, each = function(tt, lab)
      if ptr and lab.peek(ptr, 0, "u8") ~= 0 and tt % 4 == 1 then local s = C.sread(lab, ptr); path[#path + 1] = F("%d:%.0f,%.0f", tt, s.x - lab.p(1).x, s.y - lab.p(1).y) end
    end })
    lab.note(F("%s d=%d disarm at %d: p1 state %s frz %d; sword rel to P1 feet: %s", ty, d, t, C.sname(lab, 1), lab.peek(1, 0x0D, "u8"), table.concat(path, " ")))
    -- race: victim P1 ducks/jumps at k; attacker P0 ducks/jumps at k
    for _, who in ipairs({ 1, 0 }) do
      for _, how in ipairs({ "duck", "jump" }) do
        local s = {}
        for k = 1, 60 do
          lab.load(D)
          local spec = how == "duck" and { { k, 80, "down" }, { k, k, "jump" } } or { { k, k, "jump" } }
          local got = C.until_armed(lab, who, 90, who == 0 and spec or nil, who == 1 and spec or nil)
          s[#s + 1] = got and "Y" or "."
        end
        lab.note(F("   P%d %s at k=1..60 after disarm: %s", who, how, table.concat(s)))
      end
    end
  end
end
