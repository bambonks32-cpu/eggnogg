-- batch 1: waveland slide (XG-MOM-1), squash-no-block (XG-UNA-1), stationary catch (XG-THR-1), slide cross-up (XG-UNA-3)
local function hp(i) return L.peek(i, 0x9A, "i8") end

------------------------------------------------------------ A. landing-buffered slide
sec("A waveland slide")
for _, armed in ipairs({ false, true }) do
  setup(560, armed)
  local ref = trace(90, function(t) if t == 20 then return "right+jump" end return "right" end)
  local Lt
  for t = 22, 90 do if ref[t].st ~= "jump" and ref[t-1].st == "jump" then Lt = t break end end
  note(("armed=%s reference landing tick %s vx at landing %.3f"):format(tostring(armed), tostring(Lt), ref[Lt].vx))
  -- plain way: land, then press down+jump on the first tick that can slide
  for o = -12, 8 do
    setup(560, armed)
    local P0 = Lt + o
    local rows = trace(110, function(t)
      local s = "right"
      if t == 20 then s = s .. "+jump" end
      if t >= P0 then s = s .. "+down" end
      if t == P0 then s = s .. "+jump" end
      return s end)
    local land, sl, svx
    for t = 22, 110 do
      if not land and rows[t].st ~= "jump" and rows[t-1].st == "jump" then land = t end
      if not sl and rows[t].st == "duck" then sl = t; svx = rows[t].vx end
    end
    local kind = sl and (rows[sl].c88 == 1 and "SLIDE" or "duck") or "none"
    local dist = rows[110].x - rows[Lt].x
    note(("armed=%s press=land%+d land=%s %s at %s (land+%s) vx=%s x110-xLand=%.1f"):format(tostring(armed), o, tostring(land), kind,
      tostring(sl), sl and land and (sl - land) or "-", svx and f3(svx) or "-", dist))
  end
end

------------------------------------------------------------ B. squashed defender cannot block?
sec("B squash vs block")
local function duel(D, guard, squash, k)
  L.reset()
  L.place(0, { x = 780, facing = 1, sword = true })
  L.place(1, { x = 780 + D, facing = -1, sword = true })
  local g = guard ~= "" and guard or nil
  L.run(25, g, g, { log = false })
  if squash then
    L.poke(1, 0x84, "u32", bit.bor(L.peek(1, 0x84, "u32"), 0x80))
  end
  local a0 = function(t) local s = guard; if t == k then s = (s ~= "" and s .. "+" or "") .. "attack" end; return s ~= "" and s or nil end
  L.run(60, a0, g, { log = false, events = "quiet" })
  local d1 = L.find_event("p1", "st", 8) local d0 = L.find_event("p0", "st", 8)
  local sw1 = L.find_event("p1", "sw", 0)
  return (d1 and "K" or "") .. (d0 and "X" or "") .. (sw1 and not d1 and "d" or "") .. ((not d1 and not d0 and not sw1) and "." or "")
end
for _, D in ipairs({ 18, 24, 30, 36 }) do
  for _, guard in ipairs({ "", "up", "down" }) do
    lab.table(("D=%d guard(both)=%s  K=P1 killed X=P0 killed d=P1 disarmed"):format(D, guard == "" and "mid" or guard),
      { "normal", "squashed" }, lab.range(1, 16, 3), function(r, k) return duel(D, guard, r == "squashed", k) end, { corner = "P1 / stab tick" })
  end
end

------------------------------------------------------------ C. stationary catch of a frontal sword
sec("C catch")
local function catch(h, k, mode)
  L.reset()
  L.place(1, { x = 60, y = 143.85, facing = 1 }); L.poke(1, 0x0D, "i8", 120)
  L.place(0, { x = 760, facing = 1, sword = false })
  L.run(10, nil, nil, { log = false, each = function() L.poke(1, 0x0D, "i8", 120) end })
  local s = L.spawn_sword(760 + 60, 143.85 - h, -3.5, 0, 1)
  L.poke(s, 0x89, "u8", 0)
  local inp = function(t)
    local b = ""
    if t == k then b = "jump" end
    if t >= k and mode ~= "" then b = b .. (b ~= "" and "+" or "") .. mode end
    return b ~= "" and b or nil end
  L.run(50, inp, nil, { log = false, events = "quiet", each = function() L.poke(1, 0x0D, "i8", 120) end })
  local d = L.find_event("p0", "st", 8)
  local c = L.find_event("p0", "sw", 1)
  if c and (not d or c.t < d.t) then return "C" .. c.t end
  if d then return "D" end
  return "."
end
for _, mode in ipairs({ "", "right", "left" }) do
  lab.table("catch, P0 unarmed jumps at tick k, sword from the front at height h above floor, vx -3.5; mode=" .. (mode == "" and "still" or mode),
    lab.range(0, 30, 3), lab.range(1, 16, 1), function(h, k) return catch(h, k, mode) end, { corner = "h / k" })
end
-- control: no jump at all
lab.table("catch control: P0 unarmed standing still", lab.range(0, 30, 3), { "nojump" }, function(h) return catch(h, 999, "") end)

------------------------------------------------------------ D. slide-through cross-up
sec("D slide crossup")
local function crossup(rel, d, armedP1)
  L.reset()
  L.place(0, { x = 690, facing = 1, sword = false })
  L.place(1, { x = 824, facing = -1, sword = armedP1 })
  L.run(5, nil, nil, { log = false })
  local passt, rt
  local hp0 = hp(1)
  L.run(140, function(t)
    local p0, p1 = L.p(0), L.p(1)
    if not passt and p0.x > p1.x + 12 then passt = t end
    if t < 30 then return "right" end
    if not passt then return (t == 30) and "right+down+jump" or "right+down" end
    if t < passt + rel then return "down" end
    if t < passt + rel + d then return nil end
    if t == passt + rel + d then return "left+attack" end
    return "left"
  end, nil, { log = false, events = "quiet" })
  local dmg = hp0 - hp(1)
  local d1 = L.find_event("p1", "st", 8)
  local d0 = L.find_event("p0", "st", 8)
  return (passt and "" or "nopass ") .. dmg .. (d1 and "K" or "") .. (d0 and "X" or "")
end
lab.table("slide through idle unarmed P1, release down at pass+rel, left+attack d ticks later -> P1 damage", lab.range(0, 12, 2), lab.range(0, 10, 2),
  function(rel, d) return crossup(rel, d, false) end, { corner = "rel / d" })
lab.table("same vs armed P1", lab.range(0, 12, 4), lab.range(0, 10, 2), function(rel, d) return crossup(rel, d, true) end, { corner = "rel / d" })
