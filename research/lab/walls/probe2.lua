return function(lab)
  local C = lab.include("common")
  local function tr(label, x, facing, sword, inp, n, a, b)
    C.setup(lab, x, { facing = facing, sword = sword })
    local rec = C.trace(lab, n, inp)
    C.dump(lab, rec, a, b, label)
  end
  tr("Raway30", 990, 1, false, { {1,1,"jump"}, {30,30,"jump"}, {1,80,"left"} }, 40, 20, 36)
  tr("LarmedAway5", 1026, -1, true, { {1,1,"jump"}, {5,5,"jump"}, {1,80,"right"} }, 14, 1, 14)
  tr("LunarmedAway5", 1026, -1, false, { {1,1,"jump"}, {5,5,"jump"}, {1,80,"right"} }, 14, 1, 14)
  lab.note("leader " .. tostring(lab.leader()))
end
