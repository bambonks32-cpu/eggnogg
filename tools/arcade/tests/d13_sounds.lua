-- Every sound of the Arcade, played once and logged (lib/sound.lua): the hall's
-- doors, a card and its teacher, a finish without a medal, with one, new bests,
-- the choice of a ghost, the button held to leave, the medals going up in the
-- hall, "NEW DOORS OPEN", a set's chains breaking, a door that is still shut.
--
-- Run it with a recording, then check the recording against the log:
--   AUDIO=/tmp/s.wav tools/arcade/run.sh tools/arcade/tests/d13_sounds.lua 0 300
--   python3 tools/arcade/check_sounds.py /tmp/s.wav .game/inst/0/out/arcade_d13_sounds.txt
-- (with "music_volume=0" in the test game's mods/modframework.cfg, or the music is in it).
--
-- The log: "snd <tick> <voice> <a>/<b> <seconds>" for every sound the mod plays,
-- "at <tick> <seconds> <what>" for what the script does. The mod's ticks are not
-- real time (a map loads between two of them), so the game's clock in seconds is
-- logged too. Three thumps half a second apart tie that clock to the recording.
return function(dev)
  local A, game, hall, rooms, sound = dev.arcade, dev.game, dev.hall, dev.rooms, dev.sound
  local function x0() return game.player(0).x end
  sound.trace = function(clock, voice, a, b) dev.log("snd", clock, voice, tostring(a) .. "/" .. tostring(b), os.clock()) end
  local function at(what) dev.log("at", A.clock + 1, os.clock(), what) end
  local function marks(n)
    for _ = 1, n do
      mod.audio.play_sfx("thump", { freq = 1000 })
      dev.log("snd", A.clock + 1, "thump", "mark/", os.clock())
      dev.wait(30)
    end
  end
  local function walk(door)
    local right = x0() < door.mid
    dev.set(right and "right" or "left")
    dev.wait_until(function() return right and x0() >= door.mid - 2 or not right and x0() <= door.mid + 2 end, 2500)
    dev.set(nil)
  end
  local function take()                     -- the card's press: the room is mine
    dev.hold("jump", 2)
    dev.wait_until(function() return A.state == "ready" end, 60)
    dev.wait(30)
  end
  local function run(lazy)                  -- the developer's run, after `lazy` ticks of ducking on the spot
    local list, len = dev.tape.unpack(rooms[A.room_id].tape)
    if lazy > 0 then dev.hold("down", lazy) end
    at("run")
    for t = 1, len + 300 do
      if A.state ~= "run" and A.state ~= "ready" then break end
      dev.set(list[t] or list[len])
      dev.step()
    end
    dev.set(nil)
    local r = A.result
    at(("%s: %s ticks, medal %s, record %s, before %s"):format(A.state, tostring(r and r.ticks), tostring(r and r.medal), tostring(r and r.record), tostring(r and r.before)))
    dev.wait(130)
  end

  dev.wait_until(function() return A.state == "hub" end)
  dev.wait(90)
  marks(3)
  dev.wait(60)

  at("to the first door")
  walk(hall.doors[1])
  dev.wait(40)
  dev.hold("up", 3)
  dev.wait_until(function() return A.state == "card" end, 600)
  at("card " .. A.room_id)
  dev.wait_until(function() return A.demo and A.demo.phase == "play" end, 400)
  at("the teacher sets off")
  dev.wait_until(function() return A.demo.phase == "wait" end, 1500)
  at("the teacher is back")
  dev.wait(30)
  take()
  run(170)                                  -- too slow for any medal
  take()
  run(60)                                   -- a new best
  take()
  run(0)                                    -- the developer's medal, a new best
  at("the ghost to race: the developer's, none, the player's own")
  for _ = 1, 3 do
    dev.hold("right", 2)
    dev.wait(40)
  end
  for _ = 1, 2 do
    dev.hold("attack", 2)                   -- on to the next room
    dev.wait_until(function() return A.state == "card" end, 900)
    at("card " .. A.room_id)
    dev.wait(45)
    take()
    run(0)
  end
  take()
  at("the menu button, held")
  dev.hold(0x40, 50)
  dev.wait_until(function() return A.state == "hub" end, 900)
  at("the hall: two medals go up, then the news")
  dev.wait(240)
  at("left, to the first door: its medal goes up")
  walk(hall.doors[1])
  dev.wait(120)
  at("right, to the set that has opened: its chains break")
  walk(hall.doors[7])
  dev.wait(150)
  at("on to a set that is still shut, and its door tried")
  walk(hall.doors[10])
  dev.wait(40)
  dev.hold("up", 3)
  dev.wait(90)
  marks(2)
  dev.wait(30)
end
