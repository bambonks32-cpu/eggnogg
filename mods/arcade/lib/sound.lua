-- The Arcade's sounds. There are no sound files: everything is played on the
-- game's own synth (lib/game.lua), in the game's own voice: the tone it jumps
-- with, the hiss and thud it lands with, the ring of its swords. What is the
-- Arcade's is the tune:
--
--   eggs      every egg of a run sounds one step further up a scale than the
--             one before, and the last egg is always the same note, the top of
--             the scale: a run is heard as a climb, and the ear knows the
--             moment the cup is open
--   the cup   drops ring in it as they land, and it rings out when it is full
--   a finish  a thud and two notes; then the medal's sword rings into the floor
--             and the medal plays its notes: more of them, and higher, the
--             better its colour
--   the hall  its doors tick by like the entries of the game's menu, three
--             notes to a set; steel rings where steel is: chains, padlocks, a
--             medal thrown up onto its plate; its stairs are four steps up a
--             chord, or down it
--
-- The synth's voices have one loudness, the game's, and add up when they
-- sound together. So notes are played one after another, never as a chord: a
-- sound is a few steps ("so many ticks from now, this voice"), and S.tick()
-- plays what has come due. Only the sword's ring can be made quiet; it is used
-- for everything small.

return function(game)
  local S = { on = true }

  local clock = 0
  local steps = {}                        -- still to be played: { at, voice, a, b }
  local lane = 0                          -- the tick of the latest egg's note (eggs' notes keep apart)
  local cracked = -1                      -- the tick of the latest shell's crack (one a tick)

  local EGG_GAP = 4                       -- ticks between the notes of eggs that pop together
  -- Semitones from C6, the note of the game's jump.
  local EGGS = { -5, -3, 0, 2, 4, 7, 9, 12 }          -- the eggs' scale: G5 A5 C6 D6 E6 G6 A6, and C7 for the last egg
  local OPEN = { 16, 19 }                             -- ... which goes on up the chord: the cup is open
  local TITLE = { 0, 2, 4, 7, 9, 12, 14, 16 }         -- a card's name landing, letter by letter
  local MEDAL = { { 0, 4 }, { 0, 4, 7 }, { 0, 4, 7, 12 }, { 4, 7, 12, 16, 19 }, { 7, 12, 16, 19, 24 } }   -- bronze ... developer
  local DOORS = { 0, 2, 4 }                           -- the doors of a set
  local FLIGHT = { 0, 4, 7, 12 }                      -- a flight of stairs, from its foot to its head
  local STEP = 4                          -- ticks from one note of a tune to the next

  local function note(semitones) return 2 ^ (semitones / 12) end

  local function now(voice, a, b)
    if not S.on then return end
    if S.trace then S.trace(clock, voice, a, b) end
    game[voice](a, b)
  end

  local function after(ticks, voice, a, b)
    if ticks <= 0 then return now(voice, a, b) end
    steps[#steps + 1] = { at = clock + ticks, voice = voice, a = a, b = b }
  end

  -- A few notes one after another, the last one held; returns the ticks it takes.
  local function tune(wait, notes)
    for i = 1, #notes do
      after(wait + (i - 1) * STEP, "pip", note(notes[i]), i == #notes and 150 or 60)
    end
    return wait + #notes * STEP
  end

  -- Once per tick, also while the game itself is held still.
  function S.tick()
    clock = clock + 1
    local n, k = #steps, 1
    for i = 1, n do
      local s = steps[i]
      if s.at <= clock then
        now(s.voice, s.a, s.b)
      else
        steps[k] = s
        k = k + 1
      end
    end
    for i = k, n do steps[i] = nil end
  end

  -- Nothing more of what was still to come.
  function S.hush()
    steps, lane = {}, clock
  end

  ---------------------------------------------------------------- a run

  -- Egg number `done` of `total` has popped: its shell cracks at once, its
  -- note follows on the next tick (eggs that pop together run up the scale).
  function S.pop(done, total)
    if cracked ~= clock then
      cracked = clock
      now("noise", 5000, 6)
    end
    local top = #EGGS
    local step = total <= top and top - (total - done) or math.floor(1.5 + (done - 1) * (top - 1) / (total - 1))
    local wait = math.max(1, lane + EGG_GAP - clock)
    after(wait, "pip", note(EGGS[step]), 70)
    if done == total then
      for i = 1, #OPEN do after(wait + i * STEP, "pip", note(OPEN[i]), i == #OPEN and 120 or 60) end
      wait = wait + #OPEN * STEP
    end
    lane = clock + wait
  end

  -- A drop lands in the cup; the last one fills it.
  function S.drop() now("ching", 0.16, 0) end
  function S.full() now("ching", 0.5, 0.15) end

  -- The clock has run past a medal's time.
  function S.slip() now("pip", note(-12), 30) end

  -- The room starts over.
  function S.again()
    S.hush()
    now("noise", 900, 5)
  end

  -- The cup is reached. `medal`: 0 for a run too slow for any; nil for the teacher's run.
  function S.finish(medal)
    S.hush()
    now("thump", 500)
    if medal == 0 then
      after(4, "pip", note(4), 60)
      after(8, "pip", note(0), 110)
    else
      after(4, "pip", note(7), 60)
      after(8, "pip", note(12), 110)
    end
  end

  -- A medal's notes; the two best glitter after them. `record`: once more, higher, for a new best.
  local function medal(tier, wait, record)
    local notes = MEDAL[tier]
    if not notes then return end
    local t = tune(wait, notes)
    if record then
      local top = math.min(24, notes[#notes] + 12)
      after(t + 3, "pip", note(top), 30)
      after(t + 6, "pip", note(top), 90)
      t = t + 6
    end
    if tier >= 4 then
      after(t + 5, "ching", 0.3, 0)
      after(t + 13, "ching", 0.2, 0)
      if tier == 5 then after(t + 21, "ching", 0.12, 0) end
    end
  end

  -- The medal's sword comes down into the floor.
  function S.prize(tier, record)
    now("ching", 0.6, 1)
    now("thump", 300)
    medal(tier, 5, record)
  end

  ---------------------------------------------------------------- a room's card

  -- The card comes up (`age`: its ticks so far): the letters of the room's
  -- name land one after another, then the five medal swords, the ones already
  -- won (`won`: up to this one; nil if the room has no medals) more brightly.
  function S.card(age, letters, won)
    local i = age - 4
    if i >= 1 and i <= letters and i % 2 == 1 then now("pip", note(TITLE[math.min(#TITLE, (i + 1) / 2)]), 8) end
    local tier = (age - 13) / 3
    if won and tier >= 1 and tier <= 5 and tier % 1 == 0 then
      if tier <= won then now("ching", 0.32, 0.3) else now("ching", 0.13, 0) end
    end
  end

  -- A press on the card: the room is the player's.
  function S.yours() now("ching", 0.6, 0.5) end

  -- A choice was moved to its entry `i` (the ghost to race): the game's menu cursor, a note to each entry.
  function S.pick(i) now("pip", note(DOORS[i] or 0), 10) end

  -- The button that leads back to the hall is being held: a third of the way, two thirds, nearly there.
  function S.hold(part) now("pip", note(DOORS[part] or 7), 10) end

  ---------------------------------------------------------------- the hall

  -- The player comes to a door (`place`: 1..3 in its set); a shut one sounds an octave lower.
  function S.door(place, open) now("pip", note((DOORS[place] or 0) - (open and 0 or 12)), 10) end

  -- Through a door, or on to the next room.
  function S.enter()
    S.hush()
    now("ching", 0.8, 0.5)
  end

  -- A shut door was tried: its chain shakes.
  function S.locked()
    now("ching", 0.4, 0.8)
    after(1, "pip", note(-17), 50)
    after(4, "ching", 0.3, 0.8)
    after(8, "ching", 0.2, 0.8)
  end

  -- A new medal: it leaves the hand, and it hangs on its plate.
  function S.toss() now("pip", note(7), 20) end
  function S.hung(tier)
    now("ching", 0.9, 0.8)
    medal(tier, 4)
  end

  -- A set opens: a chain shakes a last time, breaks; then the set's sign lights up.
  function S.rattle()
    now("ching", 0.35, 0.8)
    after(4, "ching", 0.25, 0.8)
  end
  function S.snap()
    now("ching", 0.7, 1)
    now("thump", 900)
  end
  function S.opened() tune(0, MEDAL[3]) end

  -- The player comes to the stairwell.
  function S.well() now("pip", note(7), 10) end

  -- ... and takes the stairs: four steps, each a foot on stone and its note.
  function S.stairs(up)
    for i = 1, #FLIGHT do
      local k, wait = up and i or #FLIGHT + 1 - i, (i - 1) * 3
      after(wait, "noise", 400 + 300 * k, 4)
      after(wait + 1, "pip", note(FLIGHT[k]), i == #FLIGHT and 40 or 10)
    end
  end

  -- "NEW DOORS OPEN": a set's three doors, an octave up.
  function S.news() tune(0, { DOORS[1] + 12, DOORS[2] + 12, DOORS[3] + 12 }) end

  return S
end
