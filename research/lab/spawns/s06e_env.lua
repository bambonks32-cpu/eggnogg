-- s06e: bot camper across environments: leader x sweep, spot, kill rate per victim behaviour
return function(lab)
  local E = lab.include("camp")(lab)
  local ENVN = lab.env and lab.env.name or "arena"
  local function sgn(x) return x >= 0 and 1 or -1 end
  local function dn(d) return d > 0 and "right" or "left" end
  local function guard(p)
    local up, dw = bit.band(p.cmd, 0x20) ~= 0, bit.band(p.cmd, 0x10) ~= 0
    if up and not dw then return "high" elseif dw and not up then return "low" end
    return "mid"
  end
  local function tw(me, o) return o.x > me.x and "right" or "left" end
  local function aw(me, o) return o.x > me.x and "left" or "right" end
  -- extra victim behaviours
  local V = {}
  for k, f in pairs(E.V) do V[k] = f end
  V.hopaway = function(r, me, o) if r == 0 then return "up" end return aw(me, o) end
  V.hopover = function(r, me, o) if r == 0 then return "up" end return tw(me, o) end
  V.tjump7 = function(r, me, o) if r >= 1 then return tw(me, o) .. ((r == 7 or r == 8) and "+jump" or "") end end
  V.awthrow = function(r, me, o) if r <= 8 then return aw(me, o) .. "+attack" end return aw(me, o) end
  V.mirror = function(r, me, o)   -- copy the camper's guard height (blocks need the same height)
    if r < 1 then return nil end
    local g = guard(o)
    return g == "high" and "up" or (g == "low" and "down" or nil)
  end
  V.mirroratk = function(r, me, o)
    if r < 1 then return nil end
    local g = guard(o)
    local s = g == "high" and "up" or (g == "low" and "down" or "")
    if r >= 7 and math.abs(o.x - me.x) <= 42 and r % 6 == 1 then s = s .. "+attack" end
    return s
  end
  V.waitstab = function(r, me, o)  -- stab when the camper comes within 42 after landing, aim up
    if r >= 7 and math.abs(o.x - me.x) <= 42 and r % 5 == 2 then return "up+attack" end
    return "up"
  end
  local VO = { "none", "up", "tw", "aw", "atk", "jump", "gup", "gdown", "duck", "atk7", "mash", "thr", "runat", "runaway",
    "jumpaway", "upatk", "dnatk", "hopaway", "hopover", "tjump7", "awthrow", "mirror", "mirroratk", "waitstab" }

  local function smart2(K, SD, c)
    c = c or 0
    return function(r, me, o, st)
      if o.dead then return nil end
      local dx = o.x - me.x
      local ad, d = math.abs(dx), sgn(dx)
      local vinv = E.inv(1 - c)
      local g = guard(o)
      local aim = "up"
      if o.state == 3 then aim = "down" elseif g == "high" then aim = "down" end
      if not o.sword and o.state ~= 3 then aim = "up" end
      local dy = math.abs(o.y - me.y)
      if vinv > K then
        if ad < SD then return dn(-d) end
        return nil
      end
      if o.state == 4 and ad > 44 then return nil end  -- victim winding up a throw: wait at mid guard
      if me.state ~= 1 and me.state ~= 0 then return aim end
      if ad >= 28 and ad <= 40 and dy < 8 then
        if not st.last or r - st.last >= 6 then st.last = r; return dn(d) .. "+attack+" .. aim end
        return aim
      end
      if ad > 40 then return dn(d) .. "+" .. aim end
      if ad < 28 then return dn(-d) .. "+" .. aim end
      return aim
    end
  end

  local VS = { "none", "gup", "atk7", "waitstab", "mirror", "runaway", "hopover" }
  lab.section("S bot K=8 SD=48 (and K=4) by leader x; cols " .. table.concat(VS, " "))
  for _, K in ipairs({ 8, 4 }) do
    for L = 560, 1040, 16 do
      local cells, spots = {}, {}
      local nk, nx = 0, 0
      for _, vb in ipairs(VS) do
        local list = {}
        for si = 1, 3 do
          local r = E.trial({ lx = L, cface = 1, seed = si * 7919 + 13, cpol = smart2(K, 48), vpol = V[vb], maxr = 150 })
          list[#list + 1] = r
          if vb == "none" then spots[#spots + 1] = ("%s"):format(tostring(r.spot and math.floor(r.spot) or "?")) end
        end
        local c = E.code(list)
        if c == "K" then nk = nk + 1 end
        if c == "X" or c == "x" or c == "T" then nx = nx + 1 end
        cells[#cells + 1] = c
      end
      lab.note(("S [%s] K=%d L=%d spots=%s: %s  killed %d/%d hurt %d"):format(ENVN, K, L, table.concat(spots, ","), table.concat(cells, " "), nk, #VS, nx))
    end
  end
end
