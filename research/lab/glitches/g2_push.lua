-- push the opponent into walls with every approach
return function(lab)
  local C = lab.include("common")
  -- walls: face x, side the victim stands on (+1 = victim right of wall, attacker comes from the right moving left)
  local WALLS = {
    { name = "block1x1", vx = 624.6, side = 1 },   -- block col5 x608-624, 1 tall 1 thick
    { name = "lwall2x2", vx = 560.6, side = 1 },   -- left wall x528-560, 2 tall 2 thick, room edge
    { name = "ledge1x6", vx = 959.4, side = -1 },  -- right ledge x960-1056, 1 tall, to room edge
  }
  local function inv(t, L) L.poke(1, 0x7C, "u8", 200) end
  local function scenario(W, method, p1in, arm0, arm1, par)
    lab.reset()
    local dir = -W.side            -- attacker's move direction
    local away = W.side
    lab.place(1, { x = W.vx, facing = away, sword = arm1, from_y = 100 })
    local start = W.vx + W.side * (par.dist or 60)
    lab.place(0, { x = start, facing = dir, sword = arm0, from_y = 100 })
    lab.run(3, nil, nil, { log = false, each = inv })
    local dk = dir < 0 and "left" or "right"
    local in0
    if method == "hold" then in0 = dk
    elseif method == "slide" then
      local rel = par.rel
      in0 = function(t) if t < 20 then return dk elseif t == 20 then return dk .. "+down+jump" elseif t < rel then return "down" else return nil end end
    elseif method == "slidejump" then   -- slide then press jump to stand up at tick rel
      local rel = par.rel
      in0 = function(t) if t < 20 then return dk elseif t == 20 then return dk .. "+down+jump" elseif t < rel then return "down" elseif t == rel then return "down+jump" else return nil end end
    elseif method == "jumpon" then
      local jt = par.jt
      in0 = function(t) if t < jt then return dk elseif t == jt then return dk .. "+jump" elseif t < jt + 40 then return dk else return nil end end
    elseif method == "attack" then
      local at = par.at
      in0 = function(t) if t < at then return dk elseif t == at then return dk .. "+attack" else return nil end end
    end
    local minpen, solidt, maxsolidrun, run = 1e9, 0, 0, 0
    local firstsolid
    local tr = C.trace(lab, 120, in0, p1in, 1, { each = inv })
    for t, s in ipairs(tr) do
      local pen = (s.x - W.vx) * W.side   -- negative = into the wall
      if pen < minpen then minpen = pen end
      if s.solid then solidt = solidt + 1; run = run + 1; firstsolid = firstsolid or t; if run > maxsolidrun then maxsolidrun = run end else run = 0 end
    end
    local L = tr[#tr]
    local p0 = lab.p(0)
    local where = "same side"
    if (L.x - W.vx) * W.side < -17 then where = "OTHER SIDE" elseif L.y < 127 then where = "ON TOP" end
    if L.solid then where = "STUCK IN WALL" end
    return ("%s pen%.1f solid%d(run%d,first %s) end %.1f,%.1f %s st=%s | p0 %.1f,%.1f"):format(where, minpen, solidt, maxsolidrun, tostring(firstsolid), L.x, L.y, L.st, L.dead and "DEAD" or "", p0.x, p0.y)
  end
  for _, W in ipairs(WALLS) do
    lab.section("wall " .. W.name)
    for _, arm in ipairs({ { true, true }, { false, false }, { true, false }, { false, true } }) do
      for _, p1 in ipairs({ { "none", nil }, { "into", W.side < 0 and "right" or "left" }, { "away", W.side < 0 and "left" or "right" }, { "downjump", function(t) if t == 2 then return "down+jump" end return "down" end } }) do
        local tag = ("arm%s/%s p1=%s"):format(arm[1] and "Y" or "N", arm[2] and "Y" or "N", p1[1])
        for _, d in ipairs({ 14, 30, 60, 120 }) do
          lab.note(("%s %s hold d%d: %s"):format(W.name, tag, d, scenario(W, "hold", p1[2], arm[1], arm[2], { dist = d })))
        end
        for _, sd in ipairs({ 35, 45, 55, 65, 75, 85 }) do
        for _, rel in ipairs({ 24, 30, 36, 44, 60, 90 }) do
          lab.note(("%s %s slide d%d rel%d: %s"):format(W.name, tag, sd, rel, scenario(W, "slide", p1[2], arm[1], arm[2], { dist = sd, rel = rel })))
          lab.note(("%s %s slidejump d%d rel%d: %s"):format(W.name, tag, sd, rel, scenario(W, "slidejump", p1[2], arm[1], arm[2], { dist = sd, rel = rel })))
        end end
        for _, jt in ipairs({ 2, 6, 10, 14, 18, 22, 26 }) do
          lab.note(("%s %s jumpon jt%d: %s"):format(W.name, tag, jt, scenario(W, "jumpon", p1[2], arm[1], arm[2], { dist = 80, jt = jt })))
        end
        for _, at in ipairs({ 2, 6, 10, 14, 18, 22, 26, 30 }) do
          lab.note(("%s %s attack at%d: %s"):format(W.name, tag, at, scenario(W, "attack", p1[2], arm[1], arm[2], { dist = 60, at = at })))
        end
      end
    end
  end
end
