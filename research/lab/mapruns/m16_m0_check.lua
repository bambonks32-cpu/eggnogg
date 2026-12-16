return { map = 0, settle_ticks = 0, run = function(lab)
  lab.include("route_check")(lab, {
    { "m0-terrain-armed", "none", false, "jump@100 jump@441 jump@494 jump@543 jump@570 jump@982 jump@986 jump@1086 jump@1147 jump@1196" },
    { "m0-terrain-unarmed", "none", true, "jump@84 jump@391 jump@446 jump@515 jump@524 jump@542 jump@874 jump@902 jump@985 jump@1049 jump@1098" },
    { "m0-idle-armed", "idle", false, "slidec@2 jump@138 jump@406 jump@491 slidec@503 slidec@605 slidec@742 slidec@885 jump@1022 slidec@1137 slidec@1148 jump@1253 jump@1314 jump@1361" },
  }, { seeds = 30, win = 2 })
end }
