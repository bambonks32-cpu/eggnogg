-- Landing stab: attack on the landing tick (tick 37 of a running jump) -> ground stab at once (no throw wind-up)
return function(lab) local D = lab.include("D").init(lab)
  local res = {}
  for _, at in ipairs({ 36, 37, 38 }) do
    D.setup(560, 1, true, 1040, -1, true)
    lab.run(40, "right", nil, { log = false })
    local r = D.rec(at + 2, function(t) local m = "right"; if t == 1 then m = m .. "+jump" end; if t == at then m = m .. "+attack" end; return m end)
    res[at] = r[at].l
  end
  D.res("t02_landing_stab", res[37] == "b" and res[36] == "t" and res[38] == "t", ("press36=%s press37=%s press38=%s"):format(res[36], res[37], res[38]))
end
