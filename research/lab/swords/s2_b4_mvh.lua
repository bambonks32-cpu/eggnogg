-- B4: mid stab into a pre-held high (and low) guard: outcome vs room position (left x) and gap, attacker p0 on the left and p1 on the right
local C
return function(lab)
  C = lab.include("s2_common"); C.setup(lab)
  for _, dg in ipairs({ "up", "down" }) do
    for _, a in ipairs({ 0, 1 }) do
      lab.section(("B4 attacker p%d mid stab vs pre-held %s guard; rows = left x, cols = gap"):format(a, dg))
      for xl = 560, 1000, 20 do
        local row = {}
        for _, g in ipairs({ 22, 26, 30, 34, 38, 42 }) do
          lab.reset()
          lab.place(0, { x = xl, facing = 1, sword = true }); lab.place(1, { x = xl + g, facing = -1, sword = true })
          local p0 = a == 1 and dg or nil; local p1 = a == 0 and dg or nil
          lab.run(20, p0, p1, { log = false })
          local ia = C.sched({ { 1, 1, "attack" } })
          local r = C.trial(80, a == 0 and ia or dg, a == 1 and ia or dg)
          row[#row + 1] = ("g%d=%s"):format(g, C.oc(r))
        end
        lab.note(("B4 p%d %s xl %d: %s"):format(a, dg, xl, table.concat(row, " ")))
      end
    end
  end
end
