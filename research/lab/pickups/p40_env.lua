-- pickups in environments (MAP = maps/pkenv)
return function(lab)
  local C = lab.include("common")
  local F = C.F
  local function cx(c) return 528 + 16 * c + 8 end
  C.reset(lab)
  C.park(lab, 1, cx(18), true)
  lab.place(0, { x = cx(13), sword = false, facing = 1 })
  C.q(lab, 12)
  local S = lab.save()
  lab.note(F("floor under col1 %s col3 %s col8 %s col11 %s col15 %s(top from 0) col21 %s col24 %s col27 %s col31 %s",
    tostring(lab.floor_y(cx(1), 40)), tostring(lab.floor_y(cx(3), 40)), tostring(lab.floor_y(cx(8), 40)), tostring(lab.floor_y(cx(11), 40)),
    tostring(lab.floor_y(cx(15), 40)), tostring(lab.floor_y(cx(21), 40)), tostring(lab.floor_y(cx(24), 40)), tostring(lab.floor_y(cx(27), 40)), tostring(lab.floor_y(cx(31), 40))))

  -- drop a sword at (sx, sy) and let it settle with p0 parked far away; returns state blob and sword resting pos
  local function settle(sx, sy, ticks)
    lab.load(S)
    lab.place(0, { x = cx(15), y = 95.85, sword = false })   -- on the platform, out of the way
    local a = C.spawn(lab, sx, sy, 0, 0, 200)
    C.q(lab, ticks or 70)
    local s = C.sread(lab, a)
    return a, s
  end
  local function duck_at(a, px, py_from, facing)
    -- place p0 at px on the floor found from py_from downward, settle, duck
    lab.place(0, { x = px, from_y = py_from, sword = false, facing = facing or 1 })
    C.q(lab, 12)
    local p = lab.p(0)
    local before = C.sname(lab, 0)
    local got = C.until_armed(lab, 0, 3, { { 1, 3, "down" }, { 1, 1, "jump" } }, nil)
    return got, p, before
  end
  local function sweep(label, sx, sy, xs, py_from, settle_ticks)
    local a, s = settle(sx, sy, settle_ticks)
    local blob = lab.save()
    local res = {}
    for _, px in ipairs(xs) do
      lab.load(blob)
      if lab.peek(a, 0, "u8") == 0 then res[#res + 1] = "gone"; break end
      local got, p, st = duck_at(a, px, py_from)
      res[#res + 1] = F("%g:%s(feet %.1f,%s)", px - s.x, got and "Y" or ".", p.y, st:sub(1, 2))
    end
    lab.note(F("%s: sword rests at (%.2f, %.2f) lie %d v(%.2f,%.2f) | duck by player dx: %s", label, s.x, s.y, s.lie, s.vx, s.vy, table.concat(res, " ")))
    return a, s, blob
  end
  lab.section("duck pickups by place")
  local xs = function(c, lo, hi, st) local l = {}; for d = lo, hi, st or 2 do l[#l + 1] = c + d end; return l end
  -- corner: sword dropped against the left wall (wall right face x=544)
  sweep("corner", 547, 120, xs(547, 3, 17), 100)
  -- 1-tile tunnel, sword in the middle of it (x 592) and at its mouth (x 626)
  sweep("tunnel1 middle", cx(3) + 8, 136, xs(cx(3) + 8, -14, 14), 120)
  sweep("tunnel1 mouth outside", 628, 120, xs(628, -10, 16), 120)
  -- 2-tile tunnel (slab row 6), sword at x 672
  sweep("tunnel2 middle", 672, 125, xs(672, -14, 14), 118)
  -- against the 1-tile step (col 11 left face x=704), sword on floor next to it; player on floor left
  sweep("foot of step (left side)", 700, 120, xs(700, -16, 2), 120)
  -- player standing ON the step (top y=128), sword on floor beside it
  sweep("player on step, sword on floor at foot", 700, 120, { 706, 708, 710, 712, 716 }, 100)
  -- sword on top of the step, player on floor next to it (sword above feet)
  sweep("sword on step top, player on floor", cx(11), 100, { 690, 694, 698, 700 }, 120)
  -- platform: sword on platform, player below; player on platform, sword below
  sweep("sword on platform, player on floor below", cx(15), 80, xs(cx(15), -12, 12, 4), 100)
  sweep("sword on floor under platform, player on platform", cx(15), 125, xs(cx(15), -12, 12, 4), 60)
  sweep("sword on floor under platform, player on floor", cx(15), 125, xs(cx(15), -12, 12, 4), 100)
  -- pit edge: left edge at x=848; sword dropped at 846 (half over the edge)
  sweep("pit edge 845", 845, 120, xs(845, -16, 2), 100)
  sweep("pit edge 850 (over the pit)", 850, 120, { 836, 840, 844 }, 100)
  -- water at x 912..944; sword dropped into water, and next to it
  sweep("water middle", 928, 120, { 900, 904, 908 }, 100)
  sweep("water edge 909", 909, 120, xs(909, -14, 2), 100)
  -- spikes at x 960..992: sword on the spikes; player standing beside and on the spikes
  sweep("on spikes", 976, 120, xs(976, -14, 14), 100)
  -- mine at col 31 (x 1024..1040): sword dropped onto the mine (harmless cd 200)
  local a, s = settle(1032, 120, 120)
  lab.note(F("sword dropped on mine: rests (%.2f,%.2f) lie %d act %d; things %d", s.x, s.y, s.lie, s.active, #lab.things()))

  -- slide into places
  lab.section("slide pickups by place")
  local function slide_to(label, sx, sy, startx, dir, runT)
    local a, s = settle(sx, sy)
    lab.place(0, { x = startx, from_y = 100, sword = false, facing = dir == "right" and 1 or -1 })
    C.q(lab, 12)
    local got, dead, tr = nil, nil, {}
    lab.run(240, { { 1, 400, dir }, { runT, 400, "down" }, { runT, runT, "jump" } }, nil, { log = false, stop = function(t, lab)
      local p = lab.p(0)
      if p.sword and not got then got = t; tr[#tr + 1] = F("armed@%d x%.1f y%.1f %s", t, p.x, p.y, C.sname(lab, 0)) end
      if p.dead then dead = t; return true end
      return got ~= nil
    end })
    lab.note(F("%s: sword (%.1f,%.1f) start %d %s slide at %d -> armed %s dead %s %s | end %s", label, s.x, s.y, startx, dir, runT, tostring(got), tostring(dead), table.concat(tr, " "), C.pstr(lab.p(0))))
  end
  slide_to("slide into corner", 547, 120, 700, "left", 20)
  slide_to("slide into 1-tile tunnel (sword middle)", cx(3) + 8, 136, 700, "left", 20)
  slide_to("slide into 2-tile tunnel", 672, 125, 760, "left", 20)
  slide_to("slide to foot of step from left", 700, 120, 600, "right", 20)
  slide_to("slide off pit edge, sword at 845", 845, 120, 760, "right", 20)
  slide_to("slide off pit edge, sword at 836", 836, 120, 760, "right", 25)
  slide_to("slide onto spikes, sword on spikes", 976, 120, 870 + 40, "right", 18)
  slide_to("slide off step top to floor sword", 740, 120, 640, "right", 20)

  -- jump catches under ceilings and the 1-tile tunnel (sword floating)
  lab.section("air catch under ceilings")
  for _, c in ipairs({ { "2-tile tunnel", 672 }, { "open", cx(13) } }) do
    lab.load(S)
    lab.place(0, { x = c[2], from_y = 120, sword = false })
    C.q(lab, 12)
    local tr = {}
    lab.run(40, { { 1, 1, "jump" } }, nil, { log = false, each = function(t, lab) local p = lab.p(0); tr[#tr + 1] = F("%.1f", p.y) end })
    lab.note(F("%s jump y trace: %s", c[1], table.concat(tr, " ")))
  end
end
