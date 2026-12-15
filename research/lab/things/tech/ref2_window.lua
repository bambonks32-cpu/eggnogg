-- Reference shot 2 (through a one-tile window, map lab/things/maps/window: wall x 880..896 with a hole 16..32 px
-- above the floor; unarmed target at x 920 behind it). Standing at x 684..708, aim U1 (up on the last wind-up tick
-- only) threads the hole and kills on press+67..72 (c8). Easier variant: ground lob D3 from x 780..804.
return function(lab)
  local K = lab.include("tk")
  local ok = true
  for _, c in ipairs({ { 696, "up", 1 }, { 792, "down", 3 } }) do
    K.setup(lab, c[1], 920, false)
    local d1 = K.go(lab, 200, K.throw(2, c[2], c[3]))
    ok = K.report(lab, "ref2_window x" .. c[1] .. " " .. c[2] .. c[3], d1 ~= nil and not lab.p(0).dead, "target died at press+" .. tostring(d1 and d1 - 2)) and ok
  end
  return ok
end
