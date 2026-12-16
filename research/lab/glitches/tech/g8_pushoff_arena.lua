-- G8 demo (arena): leader at x 1000 near the exit, pit cols 22-26 behind; the victim respawns 8 px from the pit edge
-- (x 968). One stab 10 ticks after the appearance pushes the still-invulnerable body into the pit.
return function(lab)
  local C = lab.include("common2")
  lab.reset()
  C.rbox(1, 0, 32, 2, 8, 20); for c = 0, 32 do C.rt(1, c, 9, 2) end; C.rbox(1, 22, 26, 9, 11, 20)
  lab.place(0, { x = 1000, y = 143.85, facing = 1, sword = true })
  lab.place(1, { x = 700, y = 143.85, facing = -1 })
  lab.run(2, nil, nil, { log = false })
  lab.kill(1)
  lab.run(119, nil, nil, { log = false })
  mod.game.set_rng_seed(104729)
  lab.run(3, nil, nil, { log = false, stop = function(t, L) return not L.p(1).dead end })
  local sx, inv = lab.p(1).x, lab.peek(1, 0x7C, "u8")
  local k = 10
  local ev = C.watch(lab, 90, function(t) if t == k then return "left" elseif t == k + 1 then return "left+attack" end end, nil)
  local vd, ld
  for _, e in ipairs(ev) do if e.dead and e.i == 1 and not vd then vd = e end if e.dead and e.i == 0 then ld = e end end
  lab.note(("spawn x %.0f inv %d | %s"):format(sx, inv, C.evs(ev)))
  local ok = vd and vd.y > 150 and not ld
  lab.note(("RESULT %s"):format(ok and "WORKS" or "FAILS"))
end
