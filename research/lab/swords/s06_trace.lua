local L = dofile("Z:/tmp/claude-0/-home-user-eggnogg/3ee48153-4d43-5b06-8e6e-24cc9bd4dadc/scratchpad/lab/swords/lib.lua")
return function(lab)
  L.setup(lab)
  for _, g in ipairs({ "", "down" }) do
    lab.section("self-offbalance punish trace guard '" .. g .. "' d=10")
    L.duel(20)
    local in1 = function(t)
      local s = (t <= 3) and "up" or g
      if t == 14 then s = s .. "+attack" end
      return s
    end
    local r = L.go(30, { { 3, 3, "attack" } }, in1, { trace = true })
    L.dump(r)
  end
  lab.section("press attack k=10 then follow-up at 37 trace")
  L.duel(20)
  local r = L.go(60, nil, function(t)
    local s = (t <= 10) and "up" or ""
    if t == 10 or t == 37 then s = s .. "+attack" end
    return s
  end, { trace = true })
  L.dump(r)
end
