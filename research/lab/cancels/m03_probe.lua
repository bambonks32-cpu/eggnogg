return function(lab)
  local C = lab.include("common"); C.init(lab)
  local function trace(name, n, in0, in1)
    lab.section(name)
    local prev = ""
    lab.run(n, in0, in1, { log = false, each = function(t)
      local s = ("%s%d/%s%d frz=%d f0d=%d,%d inv=%d,%d hp=%d,%d r99=%d,%d dt=%d,%d"):format(
        C.let(0), lab.peek(0, 0x88, "u8"), C.let(1), lab.peek(1, 0x88, "u8"), C.freeze(),
        lab.peek(0, 0x0D, "u8"), lab.peek(1, 0x0D, "u8"), lab.peek(0, 0x7C, "u8"), lab.peek(1, 0x7C, "u8"),
        lab.peek(0, 0x9A, "i8"), lab.peek(1, 0x9A, "i8"), lab.peek(0, 0x99, "i8"), lab.peek(1, 0x99, "i8"),
        lab.peek(0, 0x18, "i32") > 0 and 1 or 0, lab.peek(1, 0x18, "i32") > 0 and 1 or 0)
      if s ~= prev then
        lab.note(("%s t%d %s x0=%.1f y0=%.1f x1=%.1f y1=%.1f"):format(name, t, s, lab.peek(0, 0x24, "f32"),
          lab.peek(0, 0x28, "f32"), lab.peek(1, 0x24, "f32"), lab.peek(1, 0x28, "f32")))
        prev = s
      end
    end })
  end
  -- 1 death and respawn of p0
  C.place2(700, 1, true, 1040, -1, true)
  lab.kill(0)
  trace("kill_p0", 400, nil, nil)
  -- 2 p0 kills p1 with a stab
  C.place2(760, 1, true, 790, -1, true)
  trace("stabkill", 300, { { 1, 1, "attack" } }, nil)
  -- 3 punch on unarmed p0 (p1 punches)
  C.place2(760, 1, false, 776, -1, false)
  trace("punch_on_p0", 60, nil, { { 1, 1, "attack" } })
  C.place2(760, 1, false, 790, -1, false)
  trace("kick_on_p0", 60, nil, { { 1, 1, "attack" } })
  -- 4 p1 stab into p0 mid guard (block)
  C.place2(760, 1, true, 800, -1, true)
  trace("block_p0_guards", 60, nil, { { 1, 1, "attack" } })
  -- 5 blade press: both close, p1 holds forward (left), p0 attacks during
  for _, g in ipairs({ 14, 18, 22, 26 }) do
    C.place2(760, 1, true, 760 + g, -1, true)
    trace("press_g" .. g, 60, { { 1, 60, "right" }, { 10, 10, "attack" } }, { { 1, 60, "left" } })
  end
  -- 6 p0 punches armed p1? and unarmed p0 vs armed
  C.place2(760, 1, false, 776, -1, true)
  trace("punch_armed_p1", 60, { { 1, 1, "attack" } }, nil)
  -- 7 stab vs stab clash same height
  C.place2(760, 1, true, 800, -1, true)
  trace("clash", 60, { { 1, 1, "attack" } }, { { 1, 1, "attack" } })
end
