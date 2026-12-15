return function(lab) for _, n in ipairs({ "t06_room_entry", "t12_room_throw_run" }) do lab.section(n); lab.include(n)(lab) end end
