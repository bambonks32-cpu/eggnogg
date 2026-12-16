-- Replay a map 4 score sequence (segments as printed by score_common) with the RNG guard; returns per-segment
-- end ticks, point ticks and the end tick (end countdown non-zero).
return function(lab, mode, segs, seed, saveload)
  local C = lab.include("common")
  local function sc() return lab.peek(0x55A314, 0, "i32") end
  local function far()
    lab.poke(1, 0x78, "u8", 8); lab.poke(1, 0x18, "i32", 100); lab.poke(1, 0x0D, "u8", 0)
    lab.poke(1, 0x24, "f32", 20); lab.poke(1, 0x2C, "f32", 20); lab.poke(1, 0x28, "f32", 400); lab.poke(1, 0x30, "f32", 400)
    lab.poke(1, 0x34, "f32", 0); lab.poke(1, 0x38, "f32", 0); lab.poke(1, 0x12, "u8", 1)
  end
  local opp = mode == "parked" and function() far() return "" end or nil
  C.start(lab, { cpu = mode == "cpu", seed = seed })
  if mode == "parked" then lab.kill(1); far() end
  if saveload then local b = lab.save(); lab.load(b) end
  local T, pts, tend, d0 = 0, {}, nil, {}
  local was8 = false
  local rng = lab.peek(0x496DA0, 0, "u32")
  local function step(pol, n)
    lab.run(n, function(t) lab.poke(0x496DA0, 0, "u32", rng) return pol(t) end, opp, { log = false, each = function(t)
      rng = lab.peek(0x496DA0, 0, "u32")
      local s = sc(); if s > #pts then pts[#pts + 1] = T + t end
      if not tend and lab.peek(0x542044, 0, "i32") ~= 0 then tend = T + t end
      local st8 = lab.p(0).state == 8
      if st8 and not was8 then d0[#d0 + 1] = T + t end
      was8 = st8
    end })
    T = T + n
  end
  for _, sg in ipairs(segs) do
    local kind, dir, j1, dd, e, aim, a, act, s, upto = sg.kind, sg.dir, sg.j1, sg.dd, sg.e, sg.aim or "", sg.a or 0, sg.act, sg.s, sg.upto
    if kind == "throw" then
      step(function(t)
        local b = dir
        if j1 and (t == j1 or (dd and t == j1 + dd)) then b = b .. "+jump" end
        local k = t - (j1 or 0) - e
        if k == 0 then b = dir .. "+attack" elseif k > 0 and k <= 14 then b = dir .. "+attack" .. ((k > 14 - a) and aim or "") end
        return b end, upto - T)
    else
      step(function(t)
        if act == "duck" and t >= s and t < s + 12 then return "down" end
        if act == "slide" and t == s then return dir .. "+down+jump" end
        if act == "slide" and t > s and t < s + 15 then return dir .. "+down" end
        if j1 and j1 > 0 and (t == j1 or (dd and t == j1 + dd)) then return dir .. "+jump" end
        return dir end, upto - T)
    end
  end
  step(function() return "" end, 30)
  return pts, tend, d0
end
