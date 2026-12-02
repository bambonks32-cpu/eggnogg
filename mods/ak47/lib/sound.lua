-- Sound effects: small WAV files in assets/, with a per-sound cooldown so rapid
-- events do not stack into noise.

local sound = { volume = 0.8, last = {}, clock = 0, failed = false }

-- name -> noise frequency, noise length (ms), noise volume, thump frequency
sound.layers = {
  shot = { 900, 70, 0.9, 110 }, blast = { 700, 110, 1, 80 }, pistol = { 2300, 30, 0.6, 260 },
  sniper = { 320, 300, 1, 38 }, rocket = { 260, 380, 1, 45 }, boom = { 180, 600, 1, 32 },
}

function sound.tick() sound.clock = sound.clock + 1 end

function sound.play(name, volume)
  if sound.volume <= 0 then return end
  if sound.last[name] == sound.clock then return end
  sound.last[name] = sound.clock
  -- The game's own synth as a second layer under every shot, so a gun is never
  -- silent even if its sample cannot play on this machine.
  local layer = sound.layers[name]
  if layer then
    mod.audio.play_sfx("noise", { freq = layer[1], duration = layer[2], volume = layer[3] * sound.volume })
    mod.audio.play_sfx("thump", { freq = layer[4], volume = sound.volume })
  end
  local ok, err = mod.audio.play_sfx("assets/" .. name .. ".wav", { volume = (volume or 1) * sound.volume })
  if sound.trace then sound.trace(name, ok, err) end
  if not ok and not sound.failed then
    sound.failed = true                    -- report once, then stay quiet
    mod.warn("sound unavailable: " .. tostring(err))
  end
end

-- Picking a gun up: the game's own sword ring, pitched down, then the rack.
function sound.pickup()
  if sound.volume <= 0 then return end
  mod.audio.play_sfx("ching", { pitch = 0.55, tone = 0.8, volume = 0.9 * sound.volume })
  sound.play("bolt", 0.9)
end

return sound
