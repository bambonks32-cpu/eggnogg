local function seqs(r, a, b, f)
  local s = {}
  for t = a, math.min(b, #r) do if r[t] then s[#s+1] = f(r[t], t) end end
  return table.concat(s, " ")
end
local function short(p) return ("%s/%.2f,%.2f/%.3f,%.3f/w%d/c%d/sp%d/col%02x"):format(p.st, p.x, p.y, p.vx, p.vy, p.wj, p.c88, p.sprite, p.col) end
-- tall wall at centre col 20 (x 848..864), rows 2..8
BUILD = function() blank(9); box(20, 2, 20, 8, true) end
local WX = tx(20)
sec("jump at wall holding right, no second press")
setup(WX - 1, false)
local r = trace(80, {{1, 1, "right+jump"}, {2, 80, "right"}})
dump(r, 1, 50)
sec("jump at wall holding right, then release at 25 (hang?)")
setup(WX - 1, false)
r = trace(250, {{1, 1, "right+jump"}, {2, 24, "right"}})
note(seqs(r, 20, 250, function(p, t) return (t % 10 == 0) and (t .. ":" .. short(p)) or nil end))
sec("cling then hold left (away)")
setup(WX - 1, false)
r = trace(120, {{1, 1, "right+jump"}, {2, 30, "right"}, {31, 120, "left"}})
note(seqs(r, 28, 60, function(p, t) return t .. ":" .. short(p) end))
sec("cling then hold down")
setup(WX - 1, false)
r = trace(120, {{1, 1, "right+jump"}, {2, 30, "right"}, {31, 120, "down"}})
note(seqs(r, 28, 75, function(p, t) return t .. ":" .. short(p) end))
sec("wall jump second press sweep (T4) standing jump, hold right, press jump at 1+k")
for k = 1, 40, 1 do
  setup(WX - 1, false)
  r = trace(60, function(t) if t == 1 then return "right+jump" elseif t == 1 + k then return "jump" end return "right" end)
  local wjt
  for t = 2, #r do if r[t].wj > 0 then wjt = t break end end
  if wjt then
    note(("k=%d walljump tick %d: before %s | at %s | next %s"):format(k, wjt, short(r[wjt-1]), short(r[wjt]), short(r[wjt+1])))
  else note(("k=%d no walljump; tick 1+k: %s"):format(k, short(r[math.min(1+k, #r)]))) end
end
sec("wall jump with no direction held (released after takeoff)")
for _, k in ipairs({5, 10, 20, 30}) do
  setup(WX - 1, false)
  r = trace(60, function(t) if t == 1 then return "right+jump" elseif t == 1 + k then return "jump" end if t < 4 then return "right" end return "" end)
  local wjt
  for t = 2, #r do if r[t].wj > 0 then wjt = t break end end
  note(("k=%d noinput: wj tick %s %s"):format(k, tostring(wjt), wjt and (short(r[wjt]) .. " | " .. short(r[wjt+1])) or short(r[1+k])))
end
sec("down wall kick (T5)")
setup(WX - 1, false)
r = trace(60, function(t) if t == 1 then return "right+jump" elseif t == 12 then return "down+jump" end if t < 12 then return "right" end return "" end)
note(seqs(r, 10, 30, function(p, t) return t .. ":" .. short(p) end))
sec("wall attack launch (T9) unarmed and armed, from cling")
for _, sw in ipairs({false, true}) do
  setup(WX - 1, sw)
  r = trace(90, function(t) if t == 1 then return "right+jump" elseif t == 30 then return "attack" end if t < 30 then return "right" end return "" end)
  note("sword=" .. tostring(sw) .. " " .. seqs(r, 28, 90, function(p, t) return t .. ":" .. short(p) end))
end
sec("spam jump while holding right toward wall (single wall)")
setup(WX - 1, false)
r = trace(150, function(t) return (t % 2 == 1) and "right+jump" or "right" end)
local miny = 999
for t = 1, #r do miny = math.min(miny, r[t].y) end
note("min y " .. f2(miny))
note(seqs(r, 1, 100, function(p, t) return t .. ":" .. short(p) end))
