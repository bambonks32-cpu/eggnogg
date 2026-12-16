-- Map 2 room 5: the climb out of the dip under the overhang (dip floor y 128 at x 2736-2864, step y 112 at
-- x 2864-2880, floor y 96 from x 2880). Terrain run (P1 parked), right from the start with jj22 at 78 (clears the
-- centre room's deadly pit). From tick S0 try: right until a, then pause (no input or left) p ticks, then
-- right+jump, then right, optional second jump d ticks later. Result: tick x >= 2900 on y <= 97.
return { map = 2, settle_ticks = 0, run = function(lab)
  local C = lab.include("common"); local B = lab.include("bot")
  C.start(lab, {}); lab.kill(1)
  local opp = function() B.park(lab) return "" end
  lab.run(200, function(t) if t == 78 or t == 100 then return "right+jump" end return "right" end, opp, { log = false })
  -- run on to x 2700
  lab.run(200, "right", opp, { log = false, stop = function() return lab.p(0).x >= 2700 end })
  local p = lab.p(0); lab.note(("state at x %.1f y %.1f vx %.2f"):format(p.x, p.y, p.vx))
  local blob = lab.save()
  local best = {}
  local function try(a, pause, pb, d)
    lab.load(blob)
    local res
    lab.run(260, function(t)
      if t <= a then return "right" end
      if t <= a + pause then return pb end
      if t == a + pause + 1 or (d and t == a + pause + 1 + d) then return "right+jump" end
      return "right" end, opp, { log = false, stop = function(t)
        local q = lab.p(0)
        if q.x >= 2900 and q.y <= 97 then res = t return true end
        if q.state == 8 then return true end end })
    return res
  end
  local base = try(400, 0, "", nil)
  lab.note("no jump: " .. tostring(base))
  local top = {}
  for a = 0, 90, 2 do
    for _, pb in ipairs({ "", "left" }) do
      for _, pause in ipairs({ 0, 2, 4, 6, 8, 12, 16 }) do
        if not (pause == 0 and pb == "left") then
          for _, d in ipairs({ false, 4, 8, 12, 16, 20, 24, 30, 36 }) do
            local r = try(a, pause, pb, d)
            if r then top[#top + 1] = { r, ("a %d pause %d %s d %s"):format(a, pause, pb == "" and "none" or pb, tostring(d)) } end
          end
        end
      end
    end
  end
  table.sort(top, function(x, y) return x[1] < y[1] end)
  lab.note(("DIP %d successes; best 15:"):format(#top))
  for i = 1, math.min(15, #top) do lab.note(("DIP %d: %s"):format(top[i][1], top[i][2])) end
end }
