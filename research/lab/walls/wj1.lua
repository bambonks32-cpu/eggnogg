-- wall jump conditions on the tall map (wall cols 29-30: x 992..1024)
return function(lab)
  local C = lab.include("common")
  local WX0, WX1 = 992, 1024
  lab.reset()
  lab.note(("map: solid(990,280)=%s solid(1000,280)=%s solid(1000,60)=%s floor_y(1000)=%s floor_y(960)=%s p0y=%.2f"):format(
    tostring(lab.solid(990,280)), tostring(lab.solid(1000,280)), tostring(lab.solid(1000,60)),
    tostring(lab.floor_y(1000)), tostring(lab.floor_y(960)), lab.p(0).y))
  local function sx(side, d) if side == "R" then return WX0 - d else return WX1 + d end end
  local function dirs(side, h)
    if h == "toward" then return side == "R" and "right" or "left" end
    if h == "away" then return side == "R" and "left" or "right" end
    if h == "none" then return "" end
    return h
  end
  local function wjtrial(side, d, k, hold, extra)
    C.setup(lab, sx(side, d), { facing = side == "R" and 1 or -1, sword = extra and extra.sword })
    local h = dirs(side, hold)
    local inp = { {1,1,"jump"}, {k,k,"jump"} }
    if h ~= "" then inp[#inp+1] = {1, 80, h} end
    local rec = C.trace(lab, 80, inp)
    local t = C.first(rec, function(r) return r.wj >= 1 end)
    return t, rec
  end
  lab.section("B distance sweep: press t8, no direction")
  for _, side in ipairs({"R","L"}) do
    lab.table("dist side "..side, lab.range(-1, 9), {"t", "vx", "vy"}, function(d, col)
      local t, rec = wjtrial(side, d, 8, "none")
      if not t then return col == "t" and "no" or "" end
      if col == "t" then return t end
      if col == "vx" then return ("%.3f"):format(rec[t].vx) end
      return ("%.3f"):format(rec[t].vy)
    end, { corner = "d" })
  end
  lab.section("C press tick x held direction (d=2)")
  local holds = {"none","toward","away","up","down"}
  for _, side in ipairs({"R","L"}) do
    for _, armed in ipairs({false, true}) do
      lab.table(("press tick side %s armed %s: tick of wall jump / vy after"):format(side, tostring(armed)),
        lab.range(3, 40), holds, function(k, hold)
        local t, rec = wjtrial(side, 2, k, hold, { sword = armed })
        if not t then
          -- report where the player is at k
          return "no"
        end
        return ("%d/%.2f/%.2f"):format(t, rec[t].vx, rec[t].vy)
      end, { corner = "k" })
    end
  end
end
