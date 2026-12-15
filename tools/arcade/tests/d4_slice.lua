-- First playable loop: the hall, a door, a run, the result, a retry that beats the time,
-- the same run again, the way back to the hall and the medal going up over the door.
return function(dev)
  local A, game, things, hall, rooms = dev.arcade, dev.game, dev.things, dev.hall, dev.rooms
  local function p0() return game.player(0) end
  dev.wait_until(function() return A.state == "hub" end)
  dev.log("hub: p0", p0().x, p0().y, "view", game.view())
  dev.wait(30)
  dev.shot("s_hub")

  -- walk to the first door and go in
  local door = hall.doors[1]
  dev.set("right")
  dev.wait_until(function() return p0().x >= door.mid - 16 end, 400)
  dev.set(nil)
  dev.wait(40)
  dev.log("at the door: p0", p0().x, p0().y, "grounded", tostring(p0().grounded), "door", door.id, door.mid, "near", hall.near and hall.near.id)
  dev.shot("s_door")
  dev.hold("up", 3)
  dev.wait(5)
  dev.shot("s_wipe")
  dev.wait_until(function() return A.state == "card" end, 400)
  dev.log("room", A.room_id, "p0", p0().x, p0().y, "eggs", things.left)
  dev.wait(30)
  dev.shot("s_card")
  dev.hold("jump", 2)
  dev.wait_until(function() return A.state == "ready" end, 20)
  dev.wait(12)
  dev.shot("s_ready")

  -- A run: the developer's own, played with the buttons. `lazy` ducks first:
  -- the clock starts with the first press, so that run is slower.
  local list, len = dev.tape.unpack(rooms[A.room_id].tape)
  local function run(lazy)
    dev.wait(4)                                   -- every button up
    if lazy > 0 then dev.hold("down", lazy) end
    local shot_done = false
    for t = 1, len + 240 do
      if A.state ~= "run" and A.state ~= "ready" then break end
      dev.set(list[t] or list[len])
      if not shot_done and A.tick == (lazy > 0 and 62 or 40) then shot_done = true dev.shot(lazy > 0 and "s_run_lazy" or "s_run") end
      dev.step()
    end
    dev.set(nil)
    local r = A.result
    dev.log("run ended: state", A.state, "ticks", r and r.ticks, "medal", r and r.medal, "record", r and tostring(r.record), "before", r and r.before)
  end

  run(30)
  dev.wait(3)
  dev.shot("s_won_0")
  dev.wait(20)
  dev.shot("s_won_1")
  dev.wait(40)
  dev.shot("s_won_first")
  dev.hold("jump", 2)                             -- retry from the result
  dev.wait_until(function() return A.state == "ready" end, 60)
  dev.log("retry -> ready, tick", A.tick, "eggs", things.left, "p0", p0().x, p0().y)
  run(0)
  dev.log("the developer's run by hand: ticks", A.result and A.result.ticks, "developer", rooms[A.room_id].dev)
  dev.wait(70)
  dev.shot("s_won_better")
  dev.hold("jump", 2)
  dev.wait_until(function() return A.state == "ready" end, 60)
  run(0)
  dev.log("same inputs again: ticks", A.result and A.result.ticks, "(must equal the run before)")
  A.ask_back()
  dev.wait_until(function() return A.state == "hub" end, 400)
  dev.log("back in the hall: p0", p0().x, p0().y, "door", door.mid, "medals", hall.medals, "shown", door.shown, "of", door.tier)
  dev.wait(34)
  dev.shot("s_medal_flies")
  dev.wait(40)
  dev.log("the medal hangs: shown", door.shown)
  dev.shot("s_hub_again")
end
