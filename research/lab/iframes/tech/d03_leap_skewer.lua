-- MAP: geo_flat
-- Jump-over skewer: against a HIGH stab at gap 22 (pressed on t5), the mid-guarded defender jumps toward on t2..t5,
-- clears the stab, lands and walks (left held) into the stabber's high guard: the mid blade kills it (death t57-60).
-- Standing still the defender would be offbalanced by the stab instead.
return function(lab)
  local function go(jump)
    lab.reset(); H.put(lab, 0, 1300, 1, true); H.put(lab, 1, 1322, -1, true)
    lab.run(22, "up", nil, { log = false })
    lab.run(60, function(t) return t == 5 and "up+attack" or "up" end, function(t) if jump and t == 5 then return "jump+left" end if jump and t > 5 then return "left" end end, { log = false })
    return lab.p(0).dead, lab.p(1).dead
  end
  local a1, v1 = go(true)
  local a2, v2 = go(false)
  H.res(lab, a1 and not v1 and not a2, ("jump: stabber dead %s, defender dead %s | stand: stabber dead %s"):format(tostring(a1), tostring(v1), tostring(a2)))
end
