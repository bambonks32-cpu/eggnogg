-- ENV=walls: wall w6 (cols 25-26, x 928..960, 6 tiles); p0 left of it facing right, p1 far left
return function(lab)
  local C = lab.include("common"); C.init(lab)
  local J, AT, U, D, R, L = 2, 1, 32, 16, 4, 8
  local wx = lab.spots.w6.left.x
  lab.note(("w6.left.x=%s"):format(tostring(wx)))
  local function base_place(x) C.place2(x, 1, true, 792, -1, true) end
  local function base_placeU(x) C.place2(x, 1, false, 792, -1, true) end
  for _, armed in ipairs({ true, false }) do
    local P = armed and base_place or base_placeU
    local tag = armed and "" or "U_"
    C.S(tag .. "wall_idle", 10, function() P(wx) end)
    C.S(tag .. "wall_runinto", 30, function() P(wx - 40) end, function() return R end)
    C.S(tag .. "wall_jump_rise", 45, function() P(wx) end, function(t) return R + (t == 1 and J or 0) end)
    local function cling()
      P(wx)
      lab.run(1, "right+jump", nil, { log = false })
      C.until_(60, "right", function() return lab.peek(0, 0x88, "u8") ~= 0 end)
      lab.note(("cling at y=%.1f sub=%d"):format(lab.peek(0, 0x28, "f32"), lab.peek(0, 0x88, "u8")))
    end
    C.S(tag .. "cling_hold", 30, cling, function() return R end)
    C.S(tag .. "cling_free", 30, cling, function() return 0 end)
    C.S(tag .. "walljump1", 40, cling, function(t) return t == 1 and J or 0 end)
    C.S(tag .. "walljump_down", 30, cling, function(t) return D + (t == 1 and J or 0) end)
    C.S(tag .. "cling_attack", 40, cling, function(t) return t == 1 and AT or 0 end)
    C.S(tag .. "wall_attack_stand", 28, function() P(wx) end, function(t) return t == 1 and AT or 0 end)
  end
end
