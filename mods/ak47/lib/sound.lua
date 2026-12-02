-- Sound effects: WAV files in assets/sfx/, made by art/ak47/make_sounds.py.
--
-- Two limits of Yule's audio shape this file (measured in 2.1.1 and 2.1.2 by
-- recording the game's output; see docs/ak47-design.md):
--  * The volume given to mod.audio.play_sfx, and mod.audio.set_sfx_volume, are
--    ignored: a sound plays at its file's own level. So every sound exists at
--    several loudness steps (sound_lengths.levels) and the step nearest the
--    wanted volume is played.
--  * A mod has 8 mixer channels. A ninth sound cuts one of the playing ones
--    off mid-sound (a click). So this file keeps count of what is still
--    playing and lets minor sounds (clicks, casings, rubble) sit
--    out a crowd instead of cutting into a gunshot or an explosion.

local lengths = mod.dofile("lib/sound_lengths.lua")

local sound = { volume = 0.8, last = {}, clock = 0, failed = false, playing = {} }

local CHANNELS = 8
local FRAMES_PER_SECOND = 60
-- Sounds that may be skipped when the channels are nearly full.
local MINOR = {
  casing = true, dry = true, mag_out = true, mag_in = true, throw = true, thud = true,
  rubble = true, tank_turret = true, bike_skid = true, impact = true, fuse = true,
  bolt = true, pistol_slide = true,
}

local function is_minor(name) return MINOR[name] == true end

function sound.tick()
  sound.clock = sound.clock + 1
  local still = {}
  for i = 1, #sound.playing do
    if sound.playing[i] > sound.clock then still[#still + 1] = sound.playing[i] end
  end
  sound.playing = still
end

-- The loudness step nearest `level` (in the log sense), or nil for silence.
local function step_for(level)
  local levels = lengths.levels
  if level < levels[#levels] * 0.5 then return nil end
  local best, best_d = 1, math.huge
  for k = 1, #levels do
    local d = math.abs(math.log(level / levels[k]))
    if d < best_d then best, best_d = k, d end
  end
  return best
end

function sound.play(name, volume)
  if sound.volume <= 0 then return end
  if sound.last[name] == sound.clock then return end
  local step = step_for((volume or 1) * sound.volume)
  if not step then return end
  local busy = #sound.playing
  if busy >= CHANNELS - 2 and is_minor(name) then return end   -- the rest go through: a lost shot is worse
  sound.last[name] = sound.clock
  local ok, err = mod.audio.play_sfx(("assets/sfx/%s_%d.wav"):format(name, step), { volume = 1 })
  if sound.trace then sound.trace(name, ok, err) end
  if ok then
    local seconds = lengths.seconds[name] or 0.5
    sound.playing[#sound.playing + 1] = sound.clock + math.ceil(seconds * FRAMES_PER_SECOND)
  elseif not sound.failed then
    sound.failed = true                    -- report once, then stay quiet
    mod.warn("sound unavailable: " .. tostring(err))
  end
end

-- Picking a gun up: the rack. (It used to add the game's own sword ring too,
-- but built-in sounds always play at full level and it clipped the mix.)
function sound.pickup()
  sound.play("bolt", 0.9)
end

return sound
