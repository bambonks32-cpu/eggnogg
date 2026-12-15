-- MAP=maps/hzF. Ball/mine geyser: blasts 89 ticks apart.
return function(lab)
  local C = lab.include("common")
  lab.reset() local prev, bl = 0, {}
  lab.run(400, nil, nil, { log = false, each = function(t) local n = #C.things(lab, 4) if n < prev then bl[#bl + 1] = t end prev = n end })
  local ok = #bl >= 4 and (bl[3] - bl[1]) == 89
  lab.note(("t11 geyser: blasts at %s -> %s"):format(table.concat(bl, ","), ok and "WORKS" or "FAILS"))
end
