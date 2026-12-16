-- Stun (unarmed, punched while aiming mid vs a high punch): jump pressed during stun ticks fires on the exit tick 17; attack is dropped
return function(lab) local D = lab.include("D").init(lab)
  local out = {}
  for _, b in ipairs({ "jump", "attack" }) do
    D.setup(760, 1, false, 774, -1, false)
    lab.run(6, nil, "up", { log = false })
    local r = D.rec(30, function(t) return t == 12 and b or nil end, function(t) return t == 1 and "up+attack" or "up" end)
    out[b] = D.first(r, function(x) return x.l == (b == "jump" and "j" or "k") end)
  end
  D.res("t22_stun_buffers", out.jump == 17 and out.attack == nil, ("jump->%s attack->%s"):format(tostring(out.jump), tostring(out.attack)))
end
