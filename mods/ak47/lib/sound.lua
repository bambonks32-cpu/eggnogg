-- Sound effects: WAV files in assets/sfx/, made by art/ak47/make_sounds.py.
--
-- Two limits of Yule's audio shape this file (measured in Yule 2.1.1 and 2.1.2
-- by recording the game's output; see docs/ak47-design.md, "Sound"):
--  * The volume given to mod.audio.play_sfx, and mod.audio.set_sfx_volume, are
--    ignored: a sound plays at its file's own level. So every sound exists at
--    five loudness steps (sound_lengths.levels) and the step nearest the wanted
--    volume is played.
--  * A mod gets 8 mixer channels. Yule hands them out in rotation: the next
--    free one after the last used, and when all 8 are busy it cuts off the one
--    the rotation points at, mid-sound. This file runs the same rotation on
--    the same 8 slots (with each sound's length), so it knows which sound a new
--    one would cut off, and drops the new one instead when the victim matters
--    more (a casing never cuts off an explosion).

local lengths = mod.dofile("lib/sound_lengths.lua")

local CHANNELS = 8
local TICKS_PER_SECOND = 60
local SLACK = 3                             -- ticks a sound may start late (the mixer's 1024-sample buffer)

-- Priority: what may cut off what. Unlisted sounds are 2.
local PRIORITY = {
  -- 1: small details that can be skipped in a crowd
  casing = 1, dry = 1, mag_out = 1, mag_in = 1, throw = 1, thud = 1, rubble = 1, impact = 1,
  fuse = 1, bolt = 1, pistol_slide = 1, tank_turret = 1, bike_skid = 1, bb_tick = 1, bb_squeak = 1,
  bb_dribble = 1, bb_bounce = 1, bb_catch = 1,
  -- the engines run all the time: they give way to everything else
  tank_idle = 1, tank_move = 1,
  -- 3: the big moments, never cut off by anything smaller
  boom = 3, tank_fire = 3, tank_destroyed = 3, tank_crush = 3, rocket = 3, sniper = 3,
  bike_crash = 3, bb_dunk = 3, bb_whistle = 3, bb_buzzer = 3, bb_cheer = 3,
}

local sound = { volume = 0.8, clock = 0, failed = false, trace = nil }
local slot_end, slot_priority = {}, {}      -- per channel: clock tick it frees up, priority playing
for _, tier in ipairs({ "idle", "low", "mid", "high" }) do      -- the bike's motor grains
  for take = 1, 3 do PRIORITY["bike_" .. tier .. take] = 1 end
end
local next_slot = 0                         -- Yule's rotation pointer
local last_played = {}                      -- name -> clock tick it last played (one per tick)

function sound.tick() sound.clock = sound.clock + 1 end

-- Start of a match: nothing of ours is playing any more (the clock may have
-- stood still in the menus). Yule's rotation pointer carries on, so ours does too.
function sound.reset()
  for i = 0, CHANNELS - 1 do slot_end[i], slot_priority[i] = 0, 0 end
end
sound.reset()

-- The loudness step nearest `level` (in the log sense), or nil for silence.
local LEVELS = lengths.levels
local function step_for(level)
  if level < LEVELS[#LEVELS] * 0.5 then return nil end
  local best, best_d = 1, math.huge
  for k = 1, #LEVELS do
    local d = math.abs(math.log(level / LEVELS[k]))
    if d < best_d then best, best_d = k, d end
  end
  return best
end

-- The channel Yule will use next, and whether that cuts something off.
local function pick_slot()
  for i = 0, CHANNELS - 1 do
    local slot = (next_slot + i) % CHANNELS
    if slot_end[slot] <= sound.clock then return slot, false end
  end
  return next_slot % CHANNELS, true
end

function sound.play(name, volume)
  if sound.volume <= 0 or last_played[name] == sound.clock then return end
  local step = step_for((volume or 1) * sound.volume)
  if not step then return end
  local priority = PRIORITY[name] or 2
  local slot, steals = pick_slot()
  if steals and slot_priority[slot] > priority then return end   -- keep the more important sound
  last_played[name] = sound.clock
  local ok, err = mod.audio.play_sfx(("assets/sfx/%s_%d.wav"):format(name, step), { volume = 1 })
  if sound.trace then sound.trace(name, ok, err) end
  if ok then
    next_slot = (slot + 1) % CHANNELS
    slot_end[slot] = sound.clock + SLACK + math.ceil((lengths.seconds[name] or 0.5) * TICKS_PER_SECOND)
    slot_priority[slot] = priority
  elseif not sound.failed then
    sound.failed = true                     -- report once, then stay quiet
    mod.warn("sound unavailable: " .. tostring(err))
  end
end

return sound
