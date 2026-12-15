-- focused: every way to start a stab (armed) and kick/punch (unarmed); measure startup, travel, tip reach
return function(lab)
  local C = lab.include("common"); C.init(lab)
  local function measure(name, armed, prefn, inp, n)
    C.place2(600, 1, armed, 1040, -1, true)
    if prefn then prefn() end
    local x0 = lab.peek(0, 0x24, "f32")
    local vxs = lab.peek(0, 0x34, "f32")
    local first, path, last = nil, {}, nil
    local maxvx, maxtip, endt = -99, -99, nil
    local entered
    lab.run(n or 40, inp, nil, { log = false, each = function(t)
      local l = C.let(0)
      local sub = lab.peek(0, 0x88, "u8")
      if l ~= last then path[#path + 1] = l .. t; last = l end
      local vx = lab.peek(0, 0x34, "f32")
      if (l == "b" or l == "k" or l == "p" or l == "t") then
        if not entered then entered = t end
        if vx > maxvx then maxvx = vx end
        local tip = lab.peek(0, 0x5C, "f32") - x0
        if tip > maxtip then maxtip = tip end
      elseif entered and not endt then endt = t end
    end })
    local x1 = lab.peek(0, 0x24, "f32")
    lab.note(("A %-24s vx_before=%.2f start=%s end=%s maxvx=%.2f tipreach=%.1f travel=%.1f path=%s"):format(
      name, vxs, tostring(entered), tostring(endt), maxvx, maxtip, x1 - x0, table.concat(path, " ")))
  end
  local R40 = function() lab.run(40, "right", nil, { log = false }) end
  -- armed
  measure("stand_stab", true, nil, { { 1, 1, "attack" } })
  measure("fleche_tap", true, R40, { { 1, 40, "right" }, { 1, 1, "attack" } })
  measure("run_jump_land_stab", true, function() lab.run(40, "right", nil, { log = false })
    lab.run(36, { { 1, 36, "right" }, { 1, 1, "jump" } }, nil, { log = false }) end, { { 1, 40, "right" }, { 1, 1, "attack" } })
  for d = -2, 2 do
    measure("land_stab_off" .. d, true, function() lab.run(40, "right", nil, { log = false })
      lab.run(36 + d, { { 1, 40, "right" }, { 1, 1, "jump" } }, nil, { log = false }) end, { { 1, 40, "right" }, { 1, 1, "attack" } })
  end
  measure("glide_stab_t1", true, R40, { { 1, 1, "attack" } })
  measure("glide_stab_t3", true, R40, { { 3, 3, "attack" } })
  measure("turn_stab", true, R40, { { 1, 40, "left" }, { 1, 1, "attack" } })
  measure("slide_stab16", true, function() lab.run(40, "right", nil, { log = false })
    lab.run(15, { { 1, 15, "down" }, { 1, 1, "jump" } }, nil, { log = false }) end, { { 1, 40, "down" }, { 1, 1, "attack" } })
  measure("slide_stab_rel", true, function() lab.run(40, "right", nil, { log = false })
    lab.run(15, { { 1, 15, "down" }, { 1, 1, "jump" } }, nil, { log = false }) end, { { 1, 1, "attack" } })
  measure("duck_stab", true, function() lab.run(16, { { 1, 16, "down" }, { 1, 1, "jump" } }, nil, { log = false }) end,
    { { 1, 40, "down" }, { 1, 1, "attack" } })
  measure("air_fleche_rise", true, function() lab.run(3, { { 1, 1, "jump" } }, nil, { log = false }) end, { { 1, 1, "attack" } })
  measure("run_air_fleche", true, function() lab.run(40, "right", nil, { log = false })
    lab.run(3, { { 1, 3, "right" }, { 1, 1, "jump" } }, nil, { log = false }) end, { { 1, 40, "right" }, { 1, 1, "attack" } })
  measure("runjump_same_tick", true, R40, { { 1, 40, "right" }, { 1, 1, "jump+attack" } })
  -- unarmed
  measure("U_stand_kick", false, nil, { { 1, 1, "attack" } })
  measure("U_run_kick", false, R40, { { 1, 40, "right" }, { 1, 1, "attack" } })
  measure("U_land_kick", false, function() lab.run(40, "right", nil, { log = false })
    lab.run(36, { { 1, 40, "right" }, { 1, 1, "jump" } }, nil, { log = false }) end, { { 1, 40, "right" }, { 1, 1, "attack" } })
  measure("U_glide_kick", false, R40, { { 1, 1, "attack" } })
  measure("U_slide_kick16", false, function() lab.run(40, "right", nil, { log = false })
    lab.run(15, { { 1, 15, "down" }, { 1, 1, "jump" } }, nil, { log = false }) end, { { 1, 40, "down" }, { 1, 1, "attack" } })
  measure("U_air_kick", false, function() lab.run(40, "right", nil, { log = false })
    lab.run(3, { { 1, 3, "right" }, { 1, 1, "jump" } }, nil, { log = false }) end, { { 1, 40, "right" }, { 1, 1, "attack" } }, 60)
end
