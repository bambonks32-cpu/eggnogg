-- Saved runs. A run is kept as its time and tape (the buttons held on each tick) and,
-- for its ghost, as a file of what the player looked like on every tick.
--   first launch:            a run is made; its tape, played again under the hood, must give
--                            the same run pose for pose; its ghost file must read back equal
--   second launch (KEEP=1):  the saved run is found when the room is entered: the card shows
--                            the best time, the ghost runs. The room is reached another way
--                            (two other rooms first, with some play), and the saved tape must
--                            still be the saved run, pose for pose
return function(dev)
  local A, game, things, tape, store, ghost = dev.arcade, dev.game, dev.things, dev.tape, dev.store, dev.ghost
  local ID = "f1_line"
  local room = dev.rooms[ID]
  local function p0() return game.player(0) end
  dev.wait_until(function() return A.state == "hub" end)
  local saved = store.load(ID, room.hash)
  dev.log("saved run at start:", tostring(saved))
  if saved then
    for _, other in ipairs({ "f1_hurdles", "f1_steps" }) do
      A.go(other)
      dev.wait_until(function() return A.room_id == other and A.state == "card" end, 300)
      dev.hold("jump", 3) dev.wait(5)
      dev.hold("right", 25) dev.hold("right jump", 14) dev.hold("attack", 6) dev.hold("left jump", 20) dev.wait(9)
    end
  end
  A.go(ID)
  dev.wait_until(function() return A.state == "card" end, 300)
  local best = A.best[ID]
  dev.log("after entering: best", best and best.ticks, "ghost poses", best and best.poses and #best.poses)
  dev.wait(20)
  if best then dev.shot("k_card") end
  dev.hold("jump", 2)
  dev.wait_until(function() return A.state == "ready" end, 20)

  local function run(lazy, shots)
    dev.wait(4)
    if lazy > 0 then dev.hold("left", lazy) end
    dev.set("right")
    for _ = 1, 900 do
      if A.state ~= "run" and A.state ~= "ready" then break end
      local p, hop = p0(), false
      for _, e in ipairs(things.eggs) do
        local ahead = e.x - p.x
        if e.alive and e.y < p.y - 12 and ahead > 14 and ahead < 34 and p.grounded then hop = true end
      end
      dev.set(hop and "right jump" or "right")
      if shots and shots[A.tick] then dev.shot(shots[A.tick]) end
      dev.step()
    end
    dev.set(nil)
    local r = A.result
    dev.log("run ended: state", A.state, "ticks", r and r.ticks, "record", r and tostring(r.record), "before", r and r.before)
    return r and r.ticks
  end

  -- how many ticks of a played tape differ from the poses of a ghost file
  local function against_file(baked, poses, count)
    local worst, other = 0, 0
    for t = 1, count do
      local a, b = baked[t], poses[t]
      worst = math.max(worst, math.abs(a.x - b.x), math.abs(a.y - b.y))
      if a.state_blob ~= b.state_blob or a.action_blob:sub(33) ~= b.action_blob:sub(33) or a.sprite_index ~= b.sprite_index
        or a.has_sword ~= b.has_sword or a.anim_phase ~= b.anim_phase then other = other + 1 end
    end
    return worst, other
  end

  if best then
    local list, count = tape.unpack(best.text)
    local at, baked = A.bake(list, count)
    if at == count and best.poses then
      dev.log(("the saved tape in this session: finished on its last tick (%d), positions within %.4f px of the saved ghost, %d ticks with other differences"):format(count, against_file(baked, best.poses, count)))
    else
      dev.log("the saved tape in this session: DID NOT FINISH ON ITS LAST TICK", tostring(at), count, best.poses and "" or "(no ghost)")
    end
    dev.wait(10)
    dev.shot("k_ready")
    run(14, { [30] = "k_30", [70] = "k_70" })
    dev.wait(60)
    dev.shot("k_won")
    return
  end

  local first = run(0)
  best = A.best[ID]
  dev.log("tape:", best.text, "(" .. #best.text .. " characters for " .. best.ticks .. " ticks)")
  dev.log("stored:", store.load(ID, room.hash))

  -- the ghost file is written a moment into the result screen
  dev.wait(A.GHOST_SAVED + 5)
  local text = ghost.load(game.path("ghosts/" .. ID .. ".txt"))
  local read, n = ghost.unpack(text, ID, room)
  local worst, blobs = 0, 0
  if read then worst, blobs = against_file(best.poses, read, n) end
  dev.log(("ghost file: %s, %d characters, %s ticks, positions within %.4f px, %d ticks with other differences"):format(
    read and "read back" or ("NOT READ: " .. tostring(n)), text and #text or 0, tostring(n), worst, blobs))

  -- play the tape and compare it with what was recorded live
  local list, count = tape.unpack(best.text)
  local FIELDS = { "x", "y", "prev_x", "prev_y", "sprite_index", "has_sword", "anim_phase", "action_blob", "state_blob" }
  for round = 1, 2 do
    local t0 = os.clock()
    local at, baked = A.bake(list, count)
    if at ~= count then baked = nil end
    local took = os.clock() - t0
    local bad, first_bad = 0, nil
    if baked then
      for t = 1, count do
        for _, f in ipairs(FIELDS) do
          if baked[t][f] ~= best.poses[t][f] then
            bad = bad + 1
            first_bad = first_bad or ("tick " .. t .. " " .. f .. ": live " .. tostring(best.poses[t][f]) .. " tape " .. tostring(baked[t][f]))
          end
        end
      end
    end
    dev.log(("tape played %d: %s, %d ticks in %.1f ms, %d differences %s"):format(round, baked and "finished on the last tick" or "DID NOT FINISH", count, took * 1000, bad, first_bad or ""))
    dev.step()
  end

  -- a tampered tape (three ticks of other buttons in the middle) must not pass, nor one cut short
  local wrong = {}
  for t = 1, count do wrong[t] = list[t] end
  for t = math.floor(count / 2), math.floor(count / 2) + 2 do wrong[t] = 0x08 end
  dev.log("tampered tape:", A.bake(wrong, count) == count and "ACCEPTED (bad)" or "rejected")
  dev.log("tape cut short:", A.bake(list, count - 1) and "ACCEPTED (bad)" or "rejected")

  -- the game is back on the room's first tick: play on from the result screen
  dev.wait(20)
  dev.hold("jump", 2)
  dev.wait_until(function() return A.state == "ready" end, 60)
  local again = run(0)
  dev.log("the same buttons after all that:", again, again == first and "SAME" or "DIFFERENT")
end
