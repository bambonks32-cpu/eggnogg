-- Is a room's first tick the same whatever the player did before? Compares the
-- saved first-tick state of one room after different ways of getting there.
-- The players must be the same, field by field ("A/B player 0: same"), and the
-- "PLAY" sums (the state without particles and counters) of two entries from the
-- same hall must be equal. The rest of the state differs in a few dozen bytes:
-- the game's particles, a few counters, the colours a fade started from.
return function(dev)
  local A, game = dev.arcade, dev.game
  local sum = dev.sum
  local poses = {}
  local function first_tick(id, label)
    dev.wait_until(function() return A.room_id == id and (A.state == "card" or A.state == "ready" or A.state == "hub") end, 2000)
    dev.wait(3)
    local blob = A.first_tick()
    dev.log(label, "size", #blob, "sum", sum(blob))
    dev.log("PLAY " .. id .. " " .. sum(dev.play_part(blob)))
    local now = game.save()
    game.load(blob)
    game.read()
    poses[blob] = { [0] = game.pose(0), [1] = game.pose(1) }
    game.load(now)
    game.read()
    return blob
  end
  -- The players' reported state, field by field.
  local function diff_poses(a, b, label)
    for index = 0, 1 do
      local pa, pb = poses[a][index], poses[b][index]
      local out = {}
      for k, va in pairs(pa) do
        local vb = pb[k]
        if type(va) == "table" then va, vb = table.concat(va, ","), table.concat(vb, ",") end
        if va ~= vb then
          if type(va) == "string" and type(vb) == "string" and #va == #vb and #va > 16 then
            local at = {}
            for i = 1, #va, 2 do
              if va:sub(i, i + 1) ~= vb:sub(i, i + 1) then at[#at + 1] = ("%x:%s/%s"):format((i - 1) / 2, va:sub(i, i + 1), vb:sub(i, i + 1)) end
            end
            out[#out + 1] = k .. " [" .. table.concat(at, " ") .. "]"
          else
            out[#out + 1] = ("%s %s/%s"):format(k, tostring(va), tostring(vb))
          end
        end
      end
      table.sort(out)
      dev.log(("  %s player %d: %s"):format(label, index, #out == 0 and "same" or table.concat(out, "; ")))
    end
  end
  local function diff(a, b, label)
    if #a ~= #b then dev.log(label, "DIFFERENT SIZES", #a, #b) return end
    local n, spans, from, last = 0, {}, nil, nil
    for i = 1, #a do
      if a:byte(i) ~= b:byte(i) then
        n = n + 1
        if not from then from = i
        elseif i - last > 8 then spans[#spans + 1] = { from, last } from = i end
        last = i
      end
    end
    if from then spans[#spans + 1] = { from, last } end
    dev.log(label, n == 0 and "IDENTICAL" or (n .. " bytes differ in " .. #spans .. " places"))
    local where = {}
    for k, s in ipairs(spans) do where[k] = s[1] - 1 end
    if n > 0 then dev.log("  offsets: " .. table.concat(where, " ")) end
    for k = 1, math.min(#spans, 6) do
      local s = spans[k]
      local ha, hb = {}, {}
      for i = s[1], math.min(s[2], s[1] + 15) do ha[#ha + 1] = ("%02x"):format(a:byte(i)) hb[#hb + 1] = ("%02x"):format(b:byte(i)) end
      dev.log(("  at %d..%d: %s | %s"):format(s[1] - 1, s[2] - 1, table.concat(ha), table.concat(hb)))
    end
  end

  local hub = first_tick("hub", "the hall, at the start:")
  dev.wait(20)
  A.go("f1_line")
  local a = first_tick("f1_line", "A from the hall:")

  A.go("f1_steps")
  first_tick("f1_steps", "(f1_steps)")
  A.go("f1_line")
  local b = first_tick("f1_line", "B from the room next door:")
  diff(a, b, "A against B:") diff_poses(a, b, "A/B")

  -- play about: close the card, run, jump, stab, then leave through the hall
  dev.hold("jump", 3) dev.wait(5)
  dev.hold("right", 30) dev.hold("right jump", 12) dev.hold("attack", 4) dev.hold("left", 25) dev.hold("down", 10)
  dev.wait(10)
  A.go("hub")
  local hub2 = first_tick("hub", "the hall, later:")
  diff(hub, hub2, "the hall, start against later:") diff_poses(hub, hub2, "hall")
  dev.hold("right", 40) dev.hold("left jump", 20) dev.wait(30)
  A.go("f1_line")
  local c = first_tick("f1_line", "C after playing and walking the hall:")
  diff(a, c, "A against C:") diff_poses(a, c, "A/C")

  -- the same way as A, a second time
  A.go("hub")
  first_tick("hub", "(the hall)")
  dev.wait(20)
  A.go("f1_line")
  local d = first_tick("f1_line", "D from the hall again:")
  diff(a, d, "A against D:") diff_poses(a, d, "A/D")

  A.go("f1_hurdles")
  first_tick("f1_hurdles", "(f1_hurdles)")
end
