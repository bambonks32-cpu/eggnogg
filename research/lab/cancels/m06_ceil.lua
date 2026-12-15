-- ENV=ceilings: c1 tunnel (1 tile high) and c2 (2 high)
return function(lab)
  local C = lab.include("common"); C.init(lab)
  local J, AT, U, D, R, L = 2, 1, 32, 16, 4, 8
  for _, c in ipairs({ "c1", "c2" }) do
    local x = lab.spots[c].inside.x
    lab.note(("%s inside x=%s"):format(c, tostring(x)))
    for _, armed in ipairs({ true, false }) do
      local tag = c .. (armed and "_" or "_U_")
      local P = function() C.place2(x, 1, armed, 1000, -1, true) end
      C.S(tag .. "idle", 10, P)
      C.S(tag .. "jump_stand", 40, P, function(t) return t == 1 and J or 0 end)
      C.S(tag .. "attack_mid", 28, P, function(t) return t == 1 and AT or 0 end)
      C.S(tag .. "duck", 25, P, function(t) return D + (t == 1 and J or 0) end)
      C.S(tag .. "jump_run", 30, function() C.place2(x - 40, 1, armed, 1000, -1, true); lab.run(14, "right", nil, { log = false }) end,
        function(t) return R + (t == 1 and J or 0) end)
      C.S(tag .. "run_through", 30, function() C.place2(x - 40, 1, armed, 1000, -1, true) end, function() return R end)
    end
  end
end
