-- Every developer run, played in a newly started game: its tape must finish the
-- room on its last tick, and what the run looks like must be what its ghost file
-- (mods/arcade/dev/<room>.txt) says, tick for tick. Run it after any change to the
-- rooms or to how the mod sets a room up:
--   tools/arcade/solve.py --check        (or tools/arcade/run.sh tools/arcade/tests/check_dev.lua)
return function(dev)
  local A, game, tape, ghost, rooms = dev.arcade, dev.game, dev.tape, dev.ghost, dev.rooms
  dev.wait_until(function() return A.state == "hub" end)
  dev.wait(10)
  local ids = {}
  for id, room in pairs(rooms) do
    if id ~= "_maps" and room.tape then ids[#ids + 1] = id end
  end
  table.sort(ids)
  local good = 0
  for _, id in ipairs(ids) do
    local room = rooms[id]
    A.go(id)
    dev.wait_until(function() return A.room_id == id and A.state == "card" end, 2000)
    dev.wait(5)
    local list, count = tape.unpack(room.tape)
    local at, baked = A.bake(list or {}, room.solved)
    local poses, n = ghost.unpack(ghost.load(game.path("dev/" .. id .. ".txt")), id, room)
    local what
    if not list or count ~= room.solved then what = "FAILED: the tape is not " .. room.solved .. " ticks long"
    elseif at ~= room.solved then what = "FAILED: the tape finishes on tick " .. tostring(at) .. ", not " .. room.solved
    elseif not poses then what = "FAILED: no ghost file of this room (" .. tostring(n) .. ")"
    elseif n ~= at then what = "FAILED: the ghost is " .. n .. " ticks long"
    else
      local worst, other = 0, 0
      for t = 1, at do
        local a, b = baked[t], poses[t]
        worst = math.max(worst, math.abs(a.x - b.x), math.abs(a.y - b.y))
        if a.state_blob ~= b.state_blob or a.action_blob:sub(33) ~= b.action_blob:sub(33) or a.sprite_index ~= b.sprite_index
          or a.has_sword ~= b.has_sword then other = other + 1 end
      end
      if worst > 0.001 or other > 0 then what = ("FAILED: the ghost differs (positions by up to %.4f px, %d ticks otherwise)"):format(worst, other)
      else what, good = ("ok, %d ticks (developer medal %d)"):format(at, room.dev), good + 1 end
    end
    dev.log(("%-12s %s"):format(id, what))
    dev.step()
  end
  dev.log(("%d of %d developer runs replay"):format(good, #ids))
end
