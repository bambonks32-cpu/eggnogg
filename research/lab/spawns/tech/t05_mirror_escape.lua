-- t05 mirror guard escape (ENV=flat): the respawned victim copies the camper's guard height every tick
-- (up when the camper's sword is high, down when low). The back-off bot camper (t04) never kills it in 150 ticks.
return function(lab)
  local E = lab.include("camp")(lab)
  local function guard(p)
    local up, dw = bit.band(p.cmd, 0x20) ~= 0, bit.band(p.cmd, 0x10) ~= 0
    if up and not dw then return "high" elseif dw and not up then return "low" end
    return "mid"
  end
  local function mirror(r, me, o)
    if r < 1 then return nil end
    local g = guard(o)
    return g == "high" and "up" or (g == "low" and "down" or nil)
  end
  local function bot(r, me, o, st)
    if o.dead then return nil end
    local dx = o.x - me.x
    local ad, d = math.abs(dx), dx >= 0 and 1 or -1
    local dn = function(s) return s > 0 and "right" or "left" end
    local aim = (o.state == 3 or guard(o) == "high") and "down" or "up"
    if E.inv(1) > 4 then if ad < 48 then return dn(-d) end return nil end
    if ad >= 28 and ad <= 40 then if not st.l or r - st.l >= 6 then st.l = r; return dn(d) .. "+attack+" .. aim end return aim end
    if ad > 40 then return dn(d) .. "+" .. aim end
    return dn(-d) .. "+" .. aim
  end
  local ok = true
  for _, setup in ipairs({ { 992, 777 }, { 752, E.seeds_for(752, 824, 1)[1] }, { 752, E.seeds_for(752, 840, 1)[1] } }) do
    local r = E.trial({ lx = setup[1], cface = 1, seed = setup[2], cpol = bot, vpol = mirror, maxr = 150 })
    lab.note(("t05 camper at %d: victim killed %s, camper killed %s"):format(setup[1], tostring(r.kill), tostring(r.cdead)))
    if r.kill then ok = false end
  end
  lab.note("t05 mirror escape " .. (ok and "WORKS" or "FAILED"))
end
