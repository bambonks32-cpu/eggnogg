-- b11b (ENV=flat): ways to kill the built-in CPU (P1). It never moves or attacks and matches guard height.
return function(lab)
  local C = lab.include("common")
  local n = lab.note
  local function cpu() lab.poke(0x55A184, 0, "u32", 1) end
  local function run(name, x0, inp, T, opts)
    opts = opts or {}
    lab.reset(); cpu()
    if opts.build then opts.build() end
    lab.place(1, { x = opts.cx or 900, facing = opts.cface or -1, sword = opts.csword ~= false }); lab.place(0, { x = x0, facing = opts.face or 1, sword = opts.armed ~= false })
    lab.run(2, nil, nil, { log = false })
    local ev = C.watch(lab, T or 150, inp, nil)
    local k, x = nil, nil
    for _, e in ipairs(ev) do if e.dead and not k then k = e end end
    return k and ((k.i == 1 and "K" or "X") .. k.t .. (k.y > 160 and "p" or "")) or ".", lab.p(1)
  end
  lab.section("A throws at the CPU: distance x aim (aim held on the last wind-up ticks)")
  local AIM = { N = nil, U1 = "up", D = "down" }
  for _, aim in ipairs({ "N", "U1", "D" }) do
    local cells = {}
    for d = 80, 320, 40 do
      local r = run("", 900 - d - 12, function(t)
        if t <= 6 then return "right" end
        if t <= 22 then local a = AIM[aim]; if a and t >= (aim == "U1" and 21 or 17) then return "right+attack+" .. a end return "right+attack" end
      end, 150)
      cells[#cells + 1] = ("d%d:%s"):format(d, r)
    end
    n(("throw aim %-2s: %s"):format(aim, table.concat(cells, " ")))
  end
  lab.section("B jump attacks (jump toward, attack at tick j, aim)")
  for _, aim in ipairs({ "", "down", "up" }) do
    for _, d in ipairs({ 40, 56, 72 }) do
      local cells = {}
      for j = 2, 20, 3 do
        local r = run("", 900 - d, function(t)
          local a = aim ~= "" and ("+" .. aim) or ""
          if t == 1 then return "right+jump" .. a end
          if t == j then return "right+attack" .. a end
          if t < 40 then return "right" .. a end end, 120)
        cells[#cells + 1] = ("j%d:%s"):format(j, r)
      end
      n(("jump-attack aim %-4s from %d: %s"):format(aim == "" and "mid" or aim, d, table.concat(cells, " ")))
    end
  end
  lab.section("C cross-up: jump over, attack on landing toward its back")
  for _, d in ipairs({ 24, 32, 40 }) do
    local cells = {}
    for a = 20, 44, 3 do
      local r = run("", 900 - d, function(t) if t == 1 then return "right+jump" end if t < a then return "right" end if t == a then return "left" end if t == a + 1 then return "attack" end end, 120)
      cells[#cells + 1] = ("a%d:%s"):format(a, r)
    end
    n(("cross-up from %d: %s"):format(d, table.concat(cells, " ")))
  end
  lab.section("D disarm first (jump kick / kick unarmed), then stab")
  local r = run("unarmed jump kick", 840, function(t) if t == 1 then return "right+jump" elseif t == 8 then return "right+attack" end end, 120, { armed = false })
  local p = lab.p(1)
  n(("unarmed jump kick: %s, cpu sword %s"):format(r, tostring(p.sword)))
  r = run("unarmed low kick spam", 880, function(t) if t % 12 == 0 then return "down+attack" end return "down" end, 300, { armed = false })
  n(("unarmed low kicks every 12: %s cpu sword %s"):format(r, tostring(lab.p(1).sword)))
  r = run("unarmed high punch spam", 886, function(t) if t % 10 == 0 then return "up+attack" end return "up" end, 300, { armed = false })
  n(("unarmed high punches every 10: %s cpu sword %s"):format(r, tostring(lab.p(1).sword)))
  lab.section("E push the CPU into a pit (pit cols 26-30 right of it)")
  local function pit() C.rbox(1, 26, 30, 9, 11, 20) end
  for _, cx in ipairs({ 936, 944, 952 }) do
    for _, act in ipairs({ "walk", "stab", "slide" }) do
      local r2 = run("", cx - 60, function(t)
        if act == "walk" then return "right" end
        if act == "stab" then if t < 30 then return "right" elseif t % 24 == 0 then return "attack" end return nil end
        if act == "slide" then if t < 12 then return "right" elseif t == 12 then return "right+down+jump" end return "down" end end, 200, { build = pit, cx = cx })
      n(("cpu at %d (edge 944=%+d px), %s: %s"):format(cx, 944 - cx, act, r2))
    end
  end
  lab.section("F CPU facing away (back turned), stab from behind")
  for _, d in ipairs({ 20, 28, 36 }) do
    local r3 = run("", 900 - d, function(t) if t == 2 then return "attack" end end, 60, { cface = 1 })
    n(("stab its back from %d: %s"):format(d, r3))
  end
end
