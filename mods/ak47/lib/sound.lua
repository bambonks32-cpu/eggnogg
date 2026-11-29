-- Sound effects: small WAV files in assets/, with a per-sound cooldown so rapid
-- events do not stack into noise.

local sound = { volume = 0.8, last = {}, clock = 0, failed = false }

function sound.tick() sound.clock = sound.clock + 1 end

function sound.play(name, volume)
  if sound.volume <= 0 then return end
  if sound.last[name] == sound.clock then return end
  sound.last[name] = sound.clock
  if name == "shot" then
    -- The game's own synth as a second layer, so a shot is never silent even if
    -- the sample cannot play on this machine.
    mod.audio.play_sfx("noise", { freq = 900, duration = 70, volume = 0.9 * sound.volume })
    mod.audio.play_sfx("thump", { freq = 110, volume = sound.volume })
  end
  local ok, err = mod.audio.play_sfx("assets/" .. name .. ".wav", { volume = (volume or 1) * sound.volume })
  if not ok and not sound.failed then
    sound.failed = true                    -- report once, then stay quiet
    mod.warn("sound unavailable: " .. tostring(err))
  end
end

return sound
