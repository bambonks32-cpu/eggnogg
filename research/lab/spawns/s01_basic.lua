-- s01: basic respawn trace after lab.kill and after a real stab
local ffi = require("ffi")
local function P(i) return lab_ and nil end
return function(lab)
  local function st(i)
    local p = lab.p(i)
    return ("x=%.2f y=%.2f vx=%.3f vy=%.3f st=%d tm=%d f=%d sw=%s inv=%d frz=%d rt=%d hp=%d rm=%d sp=%d"):format(
      p.x, p.y, p.vx, p.vy, p.state, p.timer, p.facing, tostring(p.sword), lab.peek(i, 0x7C, "i32"),
      lab.peek(i, 0x0D, "u8"), p.respawn, lab.peek(i, 0x9A, "i8"), p.room, p.sprite)
  end
  lab.note(("game_w f32=%s i32=%s game_h f32=%s i32=%s"):format(
    lab.peek(0x55A394, 0, "f32"), lab.peek(0x55A394, 0, "i32"), lab.peek(0x55A324, 0, "f32"), lab.peek(0x55A324, 0, "i32")))
  lab.note("P0 " .. st(0)); lab.note("P1 " .. st(1))
  lab.note(("leader=%s room=%d seed=%u slot0=%x slot1=%x"):format(tostring(lab.leader()), lab.active_room(),
    lab.peek(0x496DA0, 0, "u32"), lab.ptr(0), lab.ptr(1)))

  lab.section("A kill(1) trace")
  lab.kill(1)
  lab.note("after kill: P1 " .. st(1) .. " leader=" .. tostring(lab.leader()))
  local rtick
  lab.run(200, nil, nil, { raw = true, globals = true, each = function(t)
    local p = lab.p(1)
    if not rtick and not p.dead then rtick = t; lab.note(("respawned at t=%d: %s | P0 %s"):format(t, st(1), st(0))) end
    if rtick and t <= rtick + 40 then lab.note(("t=%d P1 %s"):format(t, st(1))) end
  end })

  lab.section("B stab kill vs unarmed P1")
  for gap = 16, 48, 4 do
    lab.reset()
    lab.place(0, { x = 760, facing = 1, sword = true })
    lab.place(1, { x = 760 + gap, facing = -1, sword = false })
    lab.run(10, nil, nil, { log = false })
    local dt, rt
    lab.run(200, { {1, 1, "attack"} }, nil, { log = false, each = function(t)
      local p = lab.p(1)
      if not dt and p.dead then dt = t end
      if dt and not rt and not p.dead then rt = t; lab.note(("gap %d: death t=%d respawn t=%d (+%d) %s freeze=%d"):format(gap, dt, t, t - dt, st(1), lab.peek(0x542070,0,"i32"))) end
    end })
    if not dt then lab.note(("gap %d: no kill"):format(gap)) end
  end
  -- detailed trace of one stab kill
  lab.reset()
  lab.place(0, { x = 760, facing = 1, sword = true })
  lab.place(1, { x = 790, facing = -1, sword = false })
  lab.run(10, nil, nil, { log = false })
  lab.section("C stab kill detailed gap 30")
  lab.run(160, { {1, 1, "attack"} }, nil, { globals = true, raw = true, each = function(t)
    lab.note(("t=%d frz=%d P1 %s"):format(t, lab.peek(0x542070,0,"i32"), st(1)))
  end })
end
