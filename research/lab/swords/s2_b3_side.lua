-- B3: is the short recovery of p1's blocked stab (t24 instead of t33) about the slot, the side, or the room half?
local C
local function contact_of(r) local c = 999
  for _, k in ipairs({ "b0", "b1", "fs0", "fs1", "l0", "l1", "d0", "d1" }) do if r[k] and r[k] < c then c = r[k] end end
  return c ~= 999 and c or nil end
return function(lab)
  C = lab.include("s2_common"); C.setup(lab)
  lab.section("B3 blocked mid stab: attacker slot a, attacker side (L/R), centre x cx, gap g -> contact, attacker first jump, defender first jump, outcome")
  for _, a in ipairs({ 0, 1 }) do
    for _, side in ipairs({ "L", "R" }) do
      for _, cx in ipairs({ 620, 700, 760, 792, 830, 880, 960 }) do
        local cells = {}
        for _, g in ipairs({ 20, 30, 40 }) do
          -- attacker on the left side means attacker x = cx - g/2, facing right
          local xl = math.floor(cx - g / 2)
          local xa, xd = (side == "L") and xl or xl + g, (side == "L") and xl + g or xl
          local fa, fd = (side == "L") and 1 or -1, (side == "L") and -1 or 1
          lab.reset()
          local d = 1 - a
          lab.place(a, { x = xa, facing = fa, sword = true })
          lab.place(d, { x = xd, facing = fd, sword = true })
          lab.run(20, nil, nil, { log = false })
          local ia = C.sched({ { 1, 1, "attack" } })
          local in0, in1 = (a == 0) and ia or nil, (a == 1) and ia or nil
          local blob = lab.save()
          local r = C.trial(100, in0, in1)
          local c = contact_of(r)
          lab.load(blob)
          local ja, jd = "?", "?"
          if c then
            ja = tostring(C.first_act(a, 150, (a == 0) and in1 or in0, "jump", "jump", ia, c + 1))
            jd = tostring(C.first_act(d, 150, ia, "jump", "jump", nil, c + 1))
          end
          cells[#cells + 1] = ("g%d %s c%s atk t%s def t%s"):format(g, C.oc(r), tostring(c), ja, jd)
        end
        lab.note(("B3 atk p%d side %s cx %d: %s"):format(a, side, cx, table.concat(cells, " | ")))
      end
    end
  end
end
