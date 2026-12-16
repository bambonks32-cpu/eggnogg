-- G10 demo (arena): jump with the feet 4 px from a wall face, facing it, hold attack -> the air throw spawns the sword
-- inside the wall and it kills the thrower on the release tick.
return function(lab)
  local C = lab.include("common2")
  local function keep() lab.poke(1, 0x0D, "u8", 250) end
  lab.reset()
  C.rbox(1, 2, 30, 2, 8, 20); for c = 2, 30 do C.rt(1, c, 9, 2) end; C.rbox(1, 13, 14, 2, 8, 1)
  lab.place(1, { x = 560, y = 12, sword = false }); keep()
  lab.place(0, { x = 772, y = 143.85, facing = -1, sword = true })
  lab.run(3, nil, nil, { log = false, each = keep })
  local died, inside = nil, 0
  lab.run(60, function(t) if t == 1 then return "jump" elseif t >= 3 and t <= 18 then return "attack" end end, nil, { log = false, each = function(t, L)
    keep()
    for _, th in ipairs(L.things()) do if th.type == 2 and L.solid(th.x, th.y) then inside = inside + 1 end end
    if L.p(0).dead and not died then died = t end end })
  lab.note(("thrower died at %s, sword ticks inside solid %d"):format(tostring(died), inside))
  lab.note(("RESULT %s"):format((died and inside > 0) and "WORKS" or "FAILS"))
end
