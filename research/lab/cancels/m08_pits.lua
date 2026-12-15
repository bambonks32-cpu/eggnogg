-- ENV=pits: pit6 (x 880..976); running jump over it, matrix over the airtime above the pit
return function(lab)
  local C = lab.include("common"); C.init(lab)
  local J, AT, U, D, R, L = 2, 1, 32, 16, 4, 8
  for _, armed in ipairs({ true, false }) do
    local tag = armed and "" or "U_"
    C.S(tag .. "pit_runjump", 45, function() C.place2(800, 1, armed, 760, 1, true); lab.run(36, "right", nil, { log = false })
      lab.note(("jump from x=%.1f"):format(lab.peek(0, 0x24, "f32"))) end,
      function(t) return R + (t == 1 and J or 0) end)
    C.S(tag .. "pit_falloff", 45, function() C.place2(840, 1, armed, 760, 1, true); lab.run(10, "right", nil, { log = false }) end,
      function() return R end)
  end
end
