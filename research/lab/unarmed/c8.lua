-- c8: fastest kill routes vs scripted dummy behaviours (beam search over macros), karate arena
local function tw() return (lab.p(1).x >= lab.p(0).x) and "right" or "left" end
local function bk() return (lab.p(1).x >= lab.p(0).x) and "left" or "right" end
local function J(...) local t = {}; for _, v in ipairs({ ... }) do if v and v ~= "" then t[#t + 1] = v end end; return #t > 0 and table.concat(t, "+") or nil end
local function gtick() return lab.peek(0x547BA0, 0, "u32") end
local DUMMY = {
  passive = function() return nil end,
  guardup = function() return "up" end,
  copyaim = function() local c = lab.p(0).cmd or 0
    if bit.band(c, 0x20) ~= 0 then return "up" end
    if bit.band(c, 0x10) ~= 0 then return "down" end return nil end,
  masher = function() return (gtick() % 2 == 0) and "attack" or nil end,
  runner = function() return (lab.p(1).x >= lab.p(0).x) and "right" or "left" end,
  jumper = function() return "jump" end,
}
local function macros()
  local m = {}
  for _, n in ipairs({ 0, 1, 2, 3, 4, 6, 8, 12, 16, 24 }) do
    for _, pre in ipairs({ "w", "t", "b" }) do
      if not (n == 0 and pre ~= "w") then
        for _, aim in ipairs({ "up", "", "down" }) do
          m[#m + 1] = { name = pre .. n .. ".std" .. (aim == "" and "M" or aim:sub(1, 1):upper()), n = n, pre = pre, aim = aim, kind = "std" }
        end
        m[#m + 1] = { name = pre .. n .. ".hop", n = n, pre = pre, aim = "", kind = "hop" }
      end
    end
  end
  for _, k in ipairs({ 13, 18, 23, 28 }) do m[#m + 1] = { name = "ak" .. k, kind = "ak", k = k, n = 0 } end
  m[#m + 1] = { name = "jo.hop", kind = "jo", n = 0 }
  m[#m + 1] = { name = "jo.std", kind = "jo2", n = 0 }
  return m
end
local M = macros()
local function free() local s = S(0); return s == "stance" or s == "run" end
local function runmacro(mc, dum)
  local t = 0
  local function step(inp) lab.run(1, inp, dum(), { log = false }); t = t + 1 end
  if mc.kind == "std" or mc.kind == "hop" then
    for i = 1, mc.n do step(J(mc.aim, mc.pre == "t" and tw() or (mc.pre == "b" and bk() or nil))) end
    if mc.kind == "std" then step(J(mc.aim, "attack")) else step(J("down", tw(), "jump", "attack")) end
  elseif mc.kind == "ak" then
    local d = tw(); step(J(d, "jump"))
    for i = 2, mc.k - 1 do step(d) end
    step("attack")
  else
    local d = tw(); step(J(d, "jump"))
    for i = 1, 60 do if lab.p(0).grounded and i > 3 then break end; step(d) end
    if mc.kind == "jo" then step(J("down", tw(), "jump", "attack")) else step(J("up", "attack")) end
  end
  -- run until free
  for i = 1, 70 do if lab.p(1).dead then return t, true end; if i > 2 and free() then break end; step(mc.aim ~= "" and mc.aim or nil) end
  return t, lab.p(1).dead
end
return function(L) lab = L
  local function search(label, x0, f0, x1, f1, dname, depth, B)
    local dum = DUMMY[dname]
    setup2(0, x0, f0, 1, x1, f1)
    local beam = { { blob = lab.save(), t = 0, hp = HP(1), path = "" } }
    local best
    for dl = 1, depth do
      local nxt = {}
      for _, st in ipairs(beam) do
        for _, mc in ipairs(M) do
          lab.load(st.blob)
          local hp0 = HP(1)
          local dt, dead = runmacro(mc, dum)
          local tt = st.t + dt
          if lab.p(0).dead then
          elseif dead then if not best or tt < best.t then best = { t = tt, path = st.path .. " " .. mc.name } end
          elseif HP(1) < hp0 then nxt[#nxt + 1] = { blob = lab.save(), t = tt, hp = HP(1), path = st.path .. " " .. mc.name .. "@" .. tt } end
        end
      end
      table.sort(nxt, function(a, b) if a.hp ~= b.hp then return a.hp < b.hp end return a.t < b.t end)
      beam = {}
      for i = 1, math.min(B, #nxt) do beam[i] = nxt[i] end
      if #beam == 0 then break end
      if best and beam[1].t > best.t then break end
    end
    N("ROUTE %-26s dummy=%-8s %s", label, dname, best and fmt("kill t%d via%s", best.t, best.path) or "no kill found")
  end
  for _, dn in ipairs({ "passive", "guardup", "copyaim", "masher", "runner", "jumper" }) do
    search("front gap28", 760, 1, 788, -1, dn, 6, 8)
    search("front gap60", 760, 1, 820, -1, dn, 6, 8)
    search("behind gap28", 760, 1, 788, 1, dn, 5, 8)
  end
end
