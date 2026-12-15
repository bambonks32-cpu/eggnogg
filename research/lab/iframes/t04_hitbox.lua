-- MAP=map_ifr. Where is a held sword lethal: tip/hand offsets and attack flags per state, then
-- "walk into the sword" outcomes.
return function(lab)
  local C = lab.include("common"); C.init(lab)
  local X = 1300

  local function flags(i) return lab.peek(i, 0x80, "u32") end
  local function tipline(t, i)
    local p = lab.p(i)
    local f = p.facing
    return ("t%d st%d sp%d f%d fl=%05x tip(%+.1f,%+.1f) hand(%+.1f,%+.1f) vx%.2f a=%.1f 89=%d 99=%d"):format(t, p.state, p.sprite, f, flags(i),
      (lab.peek(i, 0x5c, "f32") - p.x) * f, lab.peek(i, 0x60, "f32") - p.y,
      (lab.peek(i, 0x54, "f32") - p.x) * f, lab.peek(i, 0x58, "f32") - p.y, p.vx, lab.peek(i, 0xa8, "f32"), lab.peek(i, 0x89, "u8"), lab.peek(i, 0x99, "i8"))
  end
  local function trace(name, n, in0, setup)
    lab.reset()
    C.put(1, 1560, -1, true, 60)     -- p1 parked on the top step, far
    C.put(0, X, 1, true)
    if setup then setup() end
    lab.run(12, nil, nil, { log = false })
    lab.section("trace " .. name)
    lab.run(n, in0, nil, { log = false, each = function(t) lab.note(name .. " " .. tipline(t, 0)) end })
  end

  trace("idle mid", 3, nil)
  trace("hold up", 14, "up")
  trace("hold down", 14, "down")
  trace("stab mid", 36, { { 1, 1, "attack" } })
  trace("stab high", 36, { { 1, 14, "up" }, { 14, 14, "attack" } })
  trace("stab low", 36, { { 1, 14, "down" }, { 14, 14, "attack" } })
  trace("run", 24, "right")
  trace("fleche", 50, { { 1, 50, "right" }, { 16, 16, "attack" } })
  trace("throw", 40, { { 1, 40, "right" }, { 16, 40, "attack" } })
  trace("jump", 36, { { 1, 1, "jump" } })
  trace("jump stab", 36, { { 1, 1, "jump" }, { 6, 6, "attack" } })
  trace("duck", 20, { { 1, 20, "down" }, { 1, 1, "jump" } })
  trace("duck attack", 40, { { 1, 40, "down" }, { 1, 1, "jump" }, { 20, 20, "attack" } })
  trace("slide", 30, { { 1, 30, "right" }, { 18, 30, "down" }, { 18, 18, "jump" } })

  -- B: walk into the sword. p0 armed does A0; p1 does A1. Outcome: K = p1 died, R = p0 died, X = both.
  local A0 = {
    { "idle mid", nil, 50 },
    { "idle high", "up", 50 },
    { "idle low", "down", 50 },
    { "walk fwd", "right", 50 },
    { "run in", "right", 110 },
    { "jump fwd", { { 1, 60, "right" }, { 1, 1, "jump" } }, 50 },
    { "duck", { { 1, 60, "down" }, { 1, 1, "jump" } }, 50 },
  }
  local A1 = {
    { "stand U", nil, false },
    { "run in U", "left", false },
    { "jump in U", { { 1, 60, "left" }, { 1, 1, "jump" } }, false },
    { "slide in U", { { 1, 60, "left" }, { 14, 60, "down" }, { 14, 14, "jump" } }, false },
    { "stand A", nil, true },
    { "run in A", "left", true },
    { "jump in A", { { 1, 60, "left" }, { 1, 1, "jump" } }, true },
  }
  lab.table("held sword: p0 action (rows) vs p1 action (cols); K=p1 dies R=p0 dies X=both, number=tick",
    (function() local l = {} for _, a in ipairs(A0) do l[#l + 1] = a[1] end return l end)(),
    (function() local l = {} for _, a in ipairs(A1) do l[#l + 1] = a[1] end return l end)(),
    function(r, c, ri, ci)
      local a0, a1 = A0[ri], A1[ci]
      local gap = a0[3]
      if a1[2] ~= nil and a0[2] == nil then gap = 110 end
      lab.reset()
      C.put(0, X, 1, true)
      C.put(1, X + gap, -1, a1[3])
      lab.run(10, nil, nil, { log = false })
      local r = C.trial(70, a0[2], a1[2])
      local cell = C.cell(r)
      lab.note(("B %s vs %s gap%d: %s | end p0 %s p1 %s"):format(a0[1], a1[1], gap, cell, lab.brief(0), lab.brief(1)))
      return cell
    end)
end
