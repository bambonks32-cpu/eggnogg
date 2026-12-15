-- Does the game's sound change the random stream, and does set_sfx_volume(0) silence it?
return { mute = false, run = function(lab)
  lab.section("fight with random parts")
  lab.reset()
  local function fight(n)
    lab.run(n, { {1, 20, "right"}, {21, 21, "attack"}, {60, 60, "jump"}, {100, 130, "left"}, {131, 131, "attack"}, {200, 260, "right"}, {230, 250, "attack"}, {300, 300, "jump"}, {320, 320, "attack"} },
      { {40, 40, "attack"}, {90, 110, "left"}, {150, 150, "jump"}, {210, 210, "attack"}, {280, 300, "right"} }, { log = true, events = true, things = true, globals = true })
  end
  fight(360)
  lab.kill(1); lab.run(200, "right", nil, { events = true, things = true })
  lab.kill(0); lab.run(200, nil, "left", { events = true, things = true })
  lab.note("rng seed now " .. tostring(mod.game.rng_seed and mod.game.rng_seed()))
  lab.section("live with sound")
  lab.reset()
  lab.show(240, { {1, 30, "right"}, {31, 31, "attack"}, {70, 70, "jump"}, {110, 140, "right+attack"}, {180, 180, "jump"} }, { {50, 50, "attack"}, {120, 120, "jump"} }, { log = false })
  local st = mod.audio.status()
  lab.note("audio status sfx_volume=" .. tostring(st.sfx_volume) .. " music_volume=" .. tostring(st.music_volume) .. " backend=" .. tostring(st.backend))
end }
