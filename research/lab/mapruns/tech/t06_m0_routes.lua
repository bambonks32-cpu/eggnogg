-- Map 0 routes (seed R = the lab's reset seed): terrain armed 1314, terrain unarmed 1196, vs idle 1477.
return { map = 0, settle_ticks = 0, run = function(lab)
  local D = lab.include("demo")
  local routes = {
    { "m0_terrain_armed", "none", false, 1314, "jump@100 jump@441 jump@494 jump@543 jump@570 jump@982 jump@986 jump@1086 jump@1147 jump@1196" },
    { "m0_terrain_unarmed", "none", true, 1196, "jump@84 jump@391 jump@446 jump@515 jump@524 jump@542 jump@874 jump@902 jump@985 jump@1049 jump@1098" },
    { "m0_vs_idle", "idle", false, 1477, "slidec@2 jump@138 jump@406 jump@491 slidec@503 slidec@605 slidec@742 slidec@885 jump@1022 slidec@1137 slidec@1148 jump@1253 jump@1314 jump@1361" },
  }
  for _, r in ipairs(routes) do
    local t = D.route(lab, r[2], r[3], r[5])
    D.result(lab, r[1], t == r[4], t, "end " .. tostring(t) .. " expected " .. r[4])
  end
end }
