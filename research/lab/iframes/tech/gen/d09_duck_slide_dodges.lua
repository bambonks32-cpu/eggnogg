-- shared demo helper (prepended to every demo by run_all.sh)
local H = {}
function H.surface(lab, x) local y = 143; while y > 34 and lab.solid(x, y) do y = y - 1 end; return y end
function H.put(lab, i, x, f, sw) lab.place(i, { x = x, from_y = H.surface(lab, x) - 1, facing = f, sword = sw }) end
function H.hp(lab, i) return lab.peek(i, 0x9A, "i8") end
function H.st(lab, i) return lab.peek(i, 0x158, "u32") end
function H.res(lab, ok, msg) lab.note(("RESULT %s %s"):format(ok and "WORKS" or "FAILS", msg or "")) end
_G.H = H
-- MAP: geo_flat
-- Posture dodges: a duck dodges a high stab and a slide dodges a mid stab (gap 24), a standing player dies to both.
return function(lab)
  local function go(aim, posture)
    lab.reset(); H.put(lab, 0, 1300, 1, true)
    if posture == "slide" then H.put(lab, 1, 1420, -1, true) else H.put(lab, 1, 1324, -1, false) end
    lab.run(22, aim, nil, { log = false })
    local vin
    if posture == "duck" then vin = { { 1, 1, "down+jump" }, { 1, 99, "down" } }
    elseif posture == "slide" then vin = { { 1, 99, "left" }, { 20, 99, "down" }, { 20, 20, "jump" } } end
    local fired = false
    lab.run(80, function(t, l) local g = math.abs(l.p(1).x - l.p(0).x)
      if posture == "slide" then if not fired and lab.p(1).sprite == 12 and g < 40 then fired = true; return (aim and aim .. "+" or "") .. "attack" end return aim end
      if t == 8 then return (aim and aim .. "+" or "") .. "attack" end return aim end, vin, { log = false })
    return lab.p(1).dead
  end
  local d1, d2, d3 = go("up", "duck"), go(nil, "slide"), go("up", "stand")
  H.res(lab, not d1 and not d2 and d3, ("ducker dead %s, slider dead %s, stander dead %s"):format(tostring(d1), tostring(d2), tostring(d3)))
end
