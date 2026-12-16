-- s2 press ring-out on built-in map 2: left player at x 2192, right player at 2212, the lethal hole starts at x 2244.
-- A press (hold up, attack t12 -> offbalance; attack t4 -> disarm) staggers the victim back into the hole: death at t54 / t46.
-- Away from the hole (x 2552) the same press only stuns / disarms.
return { map = 2, run = function(lab)
  local C = lab.include("s2c"); C.setup(lab)
  local function duel(xa, at)
    lab.reset()
    lab.place(0, { x = xa, facing = 1, sword = true }); lab.place(1, { x = xa + 20, facing = -1, sword = true })
    lab.run(20, nil, nil, { log = false })
    return C.trial(160, C.sched({ { 1, 99, "up" }, { at, at, "attack" } }), nil, { tail = 30 })
  end
  local a, b, c = duel(2192, 12), duel(2192, 4), duel(2552, 12)
  local ok = a.d1 and not a.d0 and b.d1 and not b.d0 and not c.d1
  lab.note(("RESULT s2_press_ringout_map2 %s (offbalance near hole %s, disarm near hole %s, offbalance far %s)"):format(ok and "WORKS" or "FAILS", C.oc(a), C.oc(b), C.oc(c)))
end }
