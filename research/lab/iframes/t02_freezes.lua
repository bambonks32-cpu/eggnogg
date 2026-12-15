-- run with MAP=map_ifr (5 rooms, centre room 2 spans x 1056..1584)
return function(lab)
  local C = lab.include("common"); C.init(lab)
  local X0 = 1292

  local function watch(i, label)
    local last = ""
    return function(t)
      local p = lab.p(i)
      local key = ("G%d inv%d frz%d st%d rm%d aroom%d"):format(C.freeze(), C.inv(i), C.frz(i), p.state, p.room, lab.active_room())
      if key ~= last then
        lab.note(("%s t%d %s | p%d x%.1f y%.1f jb%d ab%d | other %s"):format(label, t, key, i, p.x, p.y, p.jump_buf, p.attack_buf, C.snap(1 - i)))
        last = key
      end
    end
  end

  -- A1: room entry, P0 leader going right
  lab.reset()
  lab.note(("start p0 %s p1 %s room %d"):format(C.snap(0), C.snap(1), lab.active_room()))
  lab.section("A1 room entry p0 leader")
  lab.kill(1)
  C.put(0, 1560, 1, true, 60)   -- on the top step near the right border
  lab.run(300, "right", nil, { log = false, events = true, each = watch(1, "A1"),
    stop = function(t) return t > 30 and lab.active_room() == 3 and C.frz(1) == 0 and C.inv(1) == 0 end })

  -- A2: room entry, P1 leader going left (stand on the left wall top)
  lab.reset()
  lab.section("A2 room entry p1 leader")
  lab.kill(0)
  C.put(1, 1070, -1, true, 60)
  lab.run(300, nil, "left", { log = false, events = true, each = watch(0, "A2"),
    stop = function(t) return t > 30 and lab.active_room() == 1 and C.frz(0) == 0 and C.inv(0) == 0 end })

  -- B: what runs during hitstop. p0 stabs unarmed p1 (hit tick 1). A loose sword flies far away.
  lab.section("B hitstop contents")
  C.duel(20, true, false, X0)
  local sw = lab.spawn_sword(1150, 100, 2, 0, 0)
  lab.run(14, { { 1, 1, "attack" }, { 4, 4, "jump" } }, { { 5, 5, "jump" } }, { log = true, events = true, each = function(t)
    lab.note(("B t%d G%d sword x%.2f y%.2f vx%.2f | p1 respawn=%d st%d | p0 jb%d ab%d tm%d st%d x%.2f | ticks %d"):format(
      t, C.freeze(), lab.peek(sw, 0x24, "f32"), lab.peek(sw, 0x28, "f32"), lab.peek(sw, 0x34, "f32"),
      lab.peek(1, 0x18, "i32"), lab.p(1).state, lab.p(0).jump_buf, lab.p(0).attack_buf, lab.p(0).timer, lab.p(0).state, lab.p(0).x, C.ticks()))
  end })

  -- C: jump buffered across the hitstop. kill on tick 1 -> frozen ticks 3..8, first live tick 9.
  lab.section("C jump press tick vs takeoff, after kill")
  for k = -2, 12 do
    C.duel(20, true, false, X0)
    local seg = { { 1, 1, "attack" } }
    if k >= 1 and k ~= 1 then seg[#seg + 1] = { k, k, "jump" } end
    local take
    lab.run(30, seg, nil, { log = false, each = function(t)
      if not take and lab.p(0).vy < -1 then take = t end end })
    lab.note(("C jump at %d -> takeoff %s"):format(k, tostring(take)))
  end
  -- baseline: no kill (victim far away), press jump at tick k: takeoff tick
  for k = 2, 12, 5 do
    C.duel(200, true, false, X0 - 100)
    local take
    lab.run(30, { { 1, 1, "attack" }, { k, k, "jump" } }, nil, { log = false, each = function(t)
      if not take and lab.p(0).vy < -1 then take = t end end })
    lab.note(("C baseline(no kill) jump at %d -> takeoff %s"):format(k, tostring(take)))
  end
end
