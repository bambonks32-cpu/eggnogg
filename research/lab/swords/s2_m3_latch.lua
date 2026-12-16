-- M3: how the stab's height is set. Hold up for j ticks before the press (j = 0..4), then after the press: keep up / release / switch down.
return function(lab)
  local C = lab.include("s2_common"); C.setup(lab)
  lab.section("M3 j = ticks of up before the press (press at t=j+1); after: keep/release/down; angle at press+0,+3,+6,+10 and outcome vs M/H/L at gap 40")
  for j = 0, 4 do
    for _, after in ipairs({ "keep", "release", "down" }) do
      local row = {}
      local angs
      for _, d in ipairs({ "", "up", "down" }) do
        C.duel2(40, { pre1 = d })
        local p = j + 1
        local l = { { p, p, "attack" } }
        if j > 0 then l[#l + 1] = { 1, j, "up" } end
        if after == "keep" then l[#l + 1] = { p, 99, "up" } end
        if after == "release" then l[#l + 1] = { p, p, (j > 0) and "up" or "" } end
        if after == "down" then l[#l + 1] = { p, p, (j > 0) and "up" or "" }; l[#l + 1] = { p + 1, 99, "down" } end
        local a = {}
        local r = C.trial(40, C.sched(l), d, { each = function(t) if t == p or t == p + 3 or t == p + 6 or t == p + 10 then a[#a + 1] = ("%.0f"):format(C.guard(0)) end end })
        angs = angs or table.concat(a, "/")
        row[#row + 1] = (d == "" and "M" or d) .. "=" .. C.oc(r)
      end
      lab.note(("M3 j%d %-7s angles %s : %s"):format(j, after, angs, table.concat(row, " ")))
    end
  end
  lab.section("M3b same with down before the press (mirror) j=1,2")
  for j = 1, 2 do
    for _, after in ipairs({ "keep", "release", "up" }) do
      local row = {}
      for _, d in ipairs({ "", "up", "down" }) do
        C.duel2(40, { pre1 = d })
        local p = j + 1
        local l = { { p, p, "attack" }, { 1, j, "down" } }
        if after == "keep" then l[#l + 1] = { p, 99, "down" } end
        if after == "release" then l[#l + 1] = { p, p, "down" } end
        if after == "up" then l[#l + 1] = { p, p, "down" }; l[#l + 1] = { p + 1, 99, "up" } end
        local r = C.trial(40, C.sched(l), d)
        row[#row + 1] = (d == "" and "M" or d) .. "=" .. C.oc(r)
      end
      lab.note(("M3b j%d %-7s : %s"):format(j, after, table.concat(row, " ")))
    end
  end
end
