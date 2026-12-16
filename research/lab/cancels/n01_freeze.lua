-- Step 3: real freezes. ENV=flat.
-- (a) room entry freeze (performer = the respawned non-leader, frozen 30 ticks)
-- (b) kill hitstop while free (a loose sword kills the opponent; performer idle in stance)
-- (c) round-start countdown (poked to 89 after reset: the game's own countdown logic then runs)
-- (d) block freeze of the attacker (kick blocked) is in m04 U_kick_blocked; here the real 0x0D trace
return function(lab)
  local C = lab.include("common"); C.init(lab)
  local function trace(n, in0, in1, tag)
    local prev = ""
    lab.run(n, in0, in1, { log = false, each = function(t)
      local s = ("%s%d/%s%d gfrz=%d f0d=%d,%d inv=%d,%d room=%d "):format(C.let(0), lab.peek(0, 0x88, "u8"), C.let(1),
        lab.peek(1, 0x88, "u8"), C.freeze(), lab.peek(0, 0x0D, "u8"), lab.peek(1, 0x0D, "u8"), lab.peek(0, 0x7C, "u8"),
        lab.peek(1, 0x7C, "u8"), lab.active_room())
      if s ~= prev then lab.note(("TR %s t%d %s x0=%.1f x1=%.1f y1=%.1f"):format(tag, t, s, lab.peek(0, 0x24, "f32"),
        lab.peek(1, 0x24, "f32"), lab.peek(1, 0x28, "f32"))); prev = s end
    end })
  end
  ---------------------------------------------------------------- (b) kill hitstop while free
  local function kill_pre()
    lab.reset()
    lab.place(0, { x = 640, facing = 1, sword = true })
    lab.place(1, { x = 680, facing = -1, sword = false })
    lab.run(2, nil, nil, { log = false })
  end
  kill_pre()
  local Dt = nil
  lab.run(60, nil, "left", { log = false, each = function(t) if not Dt and C.dead(1) then Dt = t end end })
  lab.note(("sword kill: p1 dead on tick %s"):format(tostring(Dt)))
  kill_pre()
  trace(30, nil, "left", "bladewalk")
  if Dt then
    C.S("hitstop_free", 18, function() kill_pre(); lab.run(Dt - 4, nil, "left", { log = false }) end, nil, function() return 8 end, { post = 30 })
    C.S("U_hitstop_free", 18, function() kill_pre(); lab.place(0, { x = 640, facing = 1, sword = false });
      lab.run(Dt - 4, nil, "left", { log = false }) end, nil, function() return 8 end, { post = 30 })
  end
  ---------------------------------------------------------------- (c) countdown
  local function cd_pre(armed)
    return function()
      lab.reset()
      lab.place(0, { x = 700, facing = 1, sword = armed })
      lab.place(1, { x = 1000, facing = -1, sword = true })
      lab.run(5, nil, nil, { log = false })
      lab.poke(0x542048, 0, "i32", 89)
    end
  end
  cd_pre(true)()
  trace(100, "right", nil, "countdown")
  C.S("countdown", 95, cd_pre(true), nil, nil, { from = 75, post = 25 })
  C.S("U_countdown", 95, cd_pre(false), nil, nil, { from = 75, post = 25 })
  ---------------------------------------------------------------- (d) kick blocked: attacker freeze trace
  lab.reset(); lab.place(0, { x = 760, facing = 1, sword = false }); lab.place(1, { x = 788, facing = -1, sword = false })
  lab.run(20, nil, nil, { log = false })
  trace(30, { { 1, 1, "attack" } }, nil, "kickblock")
  lab.reset(); lab.place(0, { x = 760, facing = 1, sword = true }); lab.place(1, { x = 800, facing = -1, sword = true })
  lab.run(20, nil, nil, { log = false })
  trace(40, { { 1, 1, "attack" } }, nil, "stabblock")
end
