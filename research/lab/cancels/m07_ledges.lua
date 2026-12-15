-- ENV=ledges: pit5 (cols 7-11, x 640..720); p0 at its right side facing left, runs left off the edge
return function(lab)
  local C = lab.include("common"); C.init(lab)
  local J, AT, U, D, R, L = 2, 1, 32, 16, 4, 8
  local edge = 720
  for _, armed in ipairs({ true, false }) do
    local tag = armed and "" or "U_"
    local P = function(x) C.place2(x, -1, armed, 1000, -1, true) end
    C.S(tag .. "walkoff_run", 40, function() P(edge + 40) end, function() return L end)
    C.S(tag .. "walkoff_glide", 40, function() P(edge + 30) lab.run(12, "left", nil, { log = false }) end, function() return 0 end)
    C.S(tag .. "walkoff_slide", 40, function() P(edge + 90) lab.run(30, "left", nil, { log = false }) end,
      function(t) return D + (t == 1 and J or 0) end)
    C.S(tag .. "edge_attack", 30, function() P(edge + 7) end, function(t) return t == 1 and AT or 0 end)
    C.S(tag .. "edge_duck", 25, function() P(edge + 7) end, function(t) return D + (t == 1 and J or 0) end)
  end
end
