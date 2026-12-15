-- t04 back off, then punish (ENV=flat): behind setup (camper 992, spawn 952). The victim stabs as soon as it lands (+7).
-- A camper who stays at 40 px dies; one who backs off to >= 48 px while the victim is invulnerable and stabs high
-- (or low against a high guard) once invulnerability is <= 4 kills it.
return function(lab)
  local E = lab.include("camp")(lab)
  local function guard(p) if bit.band(p.cmd, 0x20) ~= 0 then return "high" end return "mid" end
  local function victim(r) if r == 7 then return "attack" end end
  local function bot(r, me, o, st)
    if o.dead then return nil end
    local dx = o.x - me.x
    local ad, d = math.abs(dx), dx >= 0 and 1 or -1
    local dn = function(s) return s > 0 and "right" or "left" end
    local aim = guard(o) == "high" and "down" or "up"
    if E.inv(1) > 4 then if ad < 48 then return dn(-d) end return nil end
    if ad >= 28 and ad <= 40 then if not st.l or r - st.l >= 6 then st.l = r; return dn(d) .. "+attack+" .. aim end return aim end
    if ad > 40 then return dn(d) .. "+" .. aim end
    return dn(-d) .. "+" .. aim
  end
  local stay = E.trial({ lx = 992, cface = 1, seed = 777, cpol = function() return "up" end, vpol = victim, maxr = 90 })
  local smart = E.trial({ lx = 992, cface = 1, seed = 777, cpol = bot, vpol = victim, maxr = 150 })
  lab.note(("t04 standing camper: camper died at +%s; back-off camper: victim died at +%s, camper died %s -> %s"):format(
    tostring(stay.cdead), tostring(smart.kill), tostring(smart.cdead), (stay.cdead and smart.kill and not smart.cdead) and "WORKS" or "FAILED"))
end
