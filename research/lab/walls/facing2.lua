-- facing during an air attack after a wall jump: depends on the opponent's side? Map blankarmed.
return function(lab)
  local C = lab.include("common")
  local rows = {}
  for _, opp in ipairs({ "left560", "right1000", "ceilR", "ceilL" }) do for _, side in ipairs({ "wallL", "wallR" }) do rows[#rows + 1] = opp .. "/" .. side end end
  lab.table("facing at stab start (attack 1 tick after the wall jump), armed; cell = facing at wj tick -> at stab", rows,
    { "hold left", "hold right", "none", "unarmed left", "unarmed right" }, function(rk, hold)
    local opp, side = rk:match("(.-)/(.*)")
    lab.reset()
    if side == "wallL" then C.box(14, 15, 3, 21) else C.box(24, 25, 3, 21) end
    local x = side == "wallL" and 786 or 910
    local armed = not hold:find("unarmed")
    lab.place(0, { x = x, facing = side == "wallL" and 1 or -1, sword = armed })
    if opp == "left560" then lab.place(1, { x = 560, sword = false }) elseif opp == "right1000" then lab.place(1, { x = 1000, sword = false })
    elseif opp == "ceilR" then lab.place(1, { x = 1000, y = 12, sword = false }) else lab.place(1, { x = 560, y = 12, sword = false }) end
    lab.run(40, { {1, 1, "jump"}, {1, 40, side == "wallL" and "left" or "right"} }, nil, { log = false, each = function() lab.poke(1, 0x0D, "u8", 5) end })
    local h = hold:match("(%a+)$"); if h == "none" then h = "" end
    local f = {}
    lab.run(8, function(t) local b = {}; if t == 1 then b[1] = "jump" end; if t == 2 then b[#b + 1] = "attack" end; if t >= 2 and h ~= "" then b[#b + 1] = h end; return table.concat(b, "+") end,
      nil, { log = false, each = function(t) f[t] = lab.p(0).facing; lab.poke(1, 0x0D, "u8", 5) end })
    return ("%d->%d"):format(f[1], f[8])
  end, { corner = "opp/wall" })
end
