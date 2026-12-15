-- action catalogue: each returns a spec for C.matrix
-- opts: armed (bool), x0, opp ("far" | "near" | gap number), pi (0/1)
local A = {}
local M = { a = 1, j = 2, r = 4, l = 8, d = 16, u = 32 }
function A.make(C, lab, opts)
  opts = opts or {}
  local armed = opts.armed ~= false
  local pi = opts.pi or 0
  local oi = 1 - pi
  local F = (pi == 0) and M.r or M.l      -- forward for the performer (faces the opponent side)
  local Bk = (pi == 0) and M.l or M.r
  local fa = (pi == 0) and 1 or -1
  local x0 = opts.x0 or ((pi == 0) and 650 or 930)
  local gap = opts.gap or 340
  local function setup_base()
    lab.reset()
    local xo = x0 + fa * gap
    lab.place(pi, { x = x0, facing = fa, sword = armed })
    lab.place(oi, { x = xo, facing = -fa, sword = opts.opp_armed ~= false })
    if opts.extra_setup then opts.extra_setup(lab, pi, oi) end
    lab.run(20, nil, nil, { log = false })
  end
  local function mine(src) -- input source for performer only
    if pi == 0 then C.go_n = nil end
    return src
  end
  local function pre(n, f) -- run n ticks with performer input f(t)
    if n <= 0 then return end
    if pi == 0 then lab.run(n, f, nil, { log = false }) else lab.run(n, nil, f, { log = false }) end
  end
  local function S(name, N, prefn, base, extra)
    local s = { name = name, N = N, pi = pi, base = base, setup = function()
      setup_base(); if prefn then prefn() end end }
    for k, v in pairs(extra or {}) do s[k] = v end
    return s
  end
  local L = {}
  L.idle = S("idle", 12, nil, function() return 0 end)
  L.guard_up = S("guard_up", 10, nil, function() return M.u end)
  L.guard_down = S("guard_down", 10, nil, function() return M.d end)
  L.run_start = S("run_start", 30, nil, function() return F end)
  L.run_turn = S("run_turn", 25, function() pre(40, function() return F end) end, function() return Bk end)
  L.glide = S("glide", 20, function() pre(40, function() return F end) end, function() return 0 end)
  L.jump_stand = S("jump_stand", 40, nil, function(t) return t == 1 and M.j or 0 end)
  L.jump_run = S("jump_run", 40, function() pre(40, function() return F end) end,
    function(t) return F + (t == 1 and M.j or 0) end)
  L.duck = S("duck", 25, nil, function(t) return M.d + (t == 1 and M.j or 0) end)
  L.crawl = S("crawl", 20, function() pre(20, function(t) return M.d + (t == 1 and M.j or 0) end) end,
    function() return M.d + F end)
  L.slide = S("slide", 45, function() pre(40, function() return F end) end,
    function(t) return M.d + (t == 1 and M.j or 0) end)
  L.attack_mid = S("attack_mid", 28, nil, function(t) return t == 1 and M.a or 0 end)
  L.attack_high = S("attack_high", 28, function() pre(10, function() return M.u end) end,
    function(t) return M.u + (t == 1 and M.a or 0) end)
  L.attack_low = S("attack_low", 28, function() pre(10, function() return M.d end) end,
    function(t) return M.d + (t == 1 and M.a or 0) end)
  L.run_attack_tap = S("run_attack_tap", 35, function() pre(40, function() return F end) end,
    function(t) return F + (t == 1 and M.a or 0) end)
  L.run_attack_hold = S("run_attack_hold", 35, function() pre(40, function() return F end) end,
    function(t) return F + (t <= 20 and M.a or 0) end)
  L.run_attack_hold_up = S("run_attack_hold_up", 30, function() pre(40, function() return F end) end,
    function(t) return F + M.u + (t <= 20 and M.a or 0) end)
  L.run_attack_hold_down = S("run_attack_hold_down", 30, function() pre(40, function() return F end) end,
    function(t) return F + M.d + (t <= 20 and M.a or 0) end)
  L.air_attack_tap = S("air_attack_tap", 40, function() pre(6, function(t) return t == 1 and M.j or 0 end) end,
    function(t) return t == 1 and M.a or 0 end)
  L.air_attack_hold = S("air_attack_hold", 35, function() pre(6, function(t) return t == 1 and M.j or 0 end) end,
    function(t) return t <= 20 and M.a or 0 end)
  L.run_jump_attack = S("run_jump_attack", 40, function()
      pre(40, function() return F end); pre(5, function(t) return F + (t == 1 and M.j or 0) end) end,
    function(t) return F + (t == 1 and M.a or 0) end)
  L.frozen = S("frozen", 34, function() lab.poke(pi, 0x0D, "u8", 30) end, function() return 0 end)
  return L
end
return A
