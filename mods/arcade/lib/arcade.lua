-- The Arcade's flow: the hall, entering a room, the run, the result.
--
-- A run in a room:
--   leaving  the cover closes over the place being left
--   settle   the players are in the new room, under the cover; after a few
--            ticks the room's first tick is saved (every attempt starts there).
--            It is the same first tick whatever happened before: see "rooms"
-- The rooms are spread over a few maps ("wings"); for a room of another wing
-- a match is started on that wing's map first, under the same cover.
--   card     (on entering) the room's card: name, goal, medals. Then the card
--            draws back and the teacher shows the room: its route played
--            through, with the buttons it holds; card and teacher take turns
--            until a press, which makes the room the player's
--   ready    the game is held still until the player presses something
--   run      the clock counts game ticks; the room's objects are checked
--   won      the clock has stopped; the medal falls, the result is shown:
--            jump = again, attack = the next room, down = the hall, left and
--            right = the ghost to race (see "the ghost")
--   dead     the player died: a short moment, then the room starts over
-- The hall ("hub") is a room without a clock, where doors lead to the others.
-- In a room the menu button starts over; held, it leads back to the hall.
--
-- A run is its tape: the buttons held on each of its ticks (lib/tape.lua).
-- The mod reads the devices itself, hands the game exactly those buttons, and
-- gives the game's random numbers a fixed start on every tick of a run, so a
-- tape played again from the room's first tick is the same run again. A best
-- run is kept as its time and tape (lib/store.lua) and, for its ghost, as a
-- file of what the player looked like on every tick (lib/ghost.lua).

return function(game, draw, rooms, things, fx, hud, tape, store, ghost, art, hall, sound)
  local bit = require("bit")
  local A = {
    state = "off", room = nil, room_id = nil, tick = 0, clock = 0, since = 0, view = nil,
    best = {}, result = nil, things = things, menu_held = 0,
    ghost = 1, ghost_at = -100,               -- the ghost to race: 1 the player's own best run, 2 the developer's, 3 none; the tick it was chosen
    card = { whole = 0, thin = 0, age = 0, wanted = false },    -- a room's card: how far all of it and its strips are in (0..1), ...
    PRIZE_FALLS = 16, PRIZE_LANDS = 28,       -- ticks into the result: the medal sword starts to fall, lands
    PROMPTS = 48,                             -- ... and what can be pressed is written out
    GHOST_SAVED = 50,                         -- ... and the new best run's ghost is written to its file
    HOLD_TO_LEAVE = 40,                       -- ticks the menu button is held to go back to the hall
    HOLD_SHOWS = 10,                          -- ... of which the first few show nothing (a press only starts the room over)
  }

  local FEET = 0.15                       -- a standing player's y is this far above the floor's top edge
  local SEED, SEED_STEP = 20261224, 7919
  local SETTLE_LOOK, SETTLE_REST = 36, 8  -- ticks: a new match fades its colours in for 32; a placed player is at rest after 8
  local FRESH = 90                        -- the game's start countdown before a match's first tick
  local ACTION = 0x3F                     -- the six play buttons
  local CARD_READ, CARD_AGAIN = 85, 55    -- ticks the whole card is up before the teacher sets off: the first time, later
  local CARD_LEAVES = 10                  -- ... of which the last few see it draw back to its strips
  local MARKS = 32                        -- button marks the teacher leaves behind, at most
  local WATCH_WAITS, WATCH_NEAR = 30, 10  -- a ghost to be watched sets off when the view is this near its start (ticks at most; pixels)
  local TEACHER_STAYS = 50                -- ticks the teacher stands at the end of its run
  local CLIMB = 14                        -- ticks the view takes up or down a flight of the hall's stairs
  local DUST = { speed_lo = 0.3, speed_hi = 1.1, up = 0.5, life_lo = 9, life_hi = 18, arc_from = math.pi, arc_to = math.pi * 2 }
  local ATTACK, JUMP, RIGHT, LEFT, DOWN, UP, MENU = 0x01, 0x02, 0x04, 0x08, 0x10, 0x20, 0x40

  local wanted = false                    -- launched from the menu: a match on the hall's map has just been started
  local start_blob, pending
  local back_from                         -- the room the hall is entered from: the player comes out of its door
  local demo                              -- on a room's card: the teacher's run (see "the teacher")
  local card_up = false                   -- the card has been seen (the cover over the room has opened)
  local pristine, current_map             -- the map the game is on, made ready and saved (see "rooms")
  local selectors = {}                    -- map -> its place in the game's map list, once it had to be searched
  local settle, settling, released = 0, nil, false
  local spots                             -- where the players of the room being entered stand
  local cam = { x = 0, y = 0, zoom = 1 }
  local want_retry, want_back = false, false
  local held = false                      -- this tick's game update is being held still
  local menu_free = true                  -- the menu button was let go since it was last the Arcade's own (see the hall)
  local paused = false                    -- the game stood still in the middle of a run
  local tier_shown = 0
  local mask_now = 0                      -- the buttons handed to the game for this tick
  local masks, poses                      -- this attempt, per tick: the buttons, and what the ghost needs of player 0
  local actor = { posed = false, parked = nil }   -- player 1, lent to the ghost while a frame is drawn
  local watch                             -- on the result: the ghost just chosen runs the room once more (see "the ghost")
  local checked = {}                      -- rooms whose saved run was looked up this session
  local unsaved                           -- the room whose new ghost is not in its file yet
  local save_ghost, teach                 -- (defined with the tapes and the teacher, below)
  local climb                             -- on the hall's stairs: { from: the view's height as they were taken, t: ticks since, to: the stairwell they lead to }

  local function log(...) if A.log then A.log(...) end end

  -- The game has no names for its maps, only places in its list ("selectors"),
  -- which depend on what else is installed. The Arcade's maps sort last, so a
  -- map is first looked for where it should be, counted from the end. A map is
  -- known by its size (no two of the Arcade's are equally wide).
  local function on_map(index)
    local size, want = game.map_size(), rooms._maps[index]
    return size and size.w == want.w and size.h == want.h
  end

  local function selector_of(index)
    return selectors[index] or game.map_count() - #rooms._maps + index - 1
  end

  -- From the main menu (or the test driver): start a match on the hall's map.
  function A.launch()
    wanted = true
    return game.start_match(selector_of(rooms.hub.map), SEED)
  end

  -- Start a match on a wing's map. Returns false if the map is not in the game's list.
  local function open_map(index, launched)
    -- (the match A.launch started is as good as a new one while it has not ticked)
    local fresh = launched and on_map(index) and game.read() and game.countdown() == FRESH
    if not fresh then
      game.start_match(selector_of(index), SEED)
      if not on_map(index) then
        -- not where it should be: look at every custom map
        selectors = {}
        for s = game.map_count() - 1, game.BUILT_IN_MAPS, -1 do
          game.start_match(s)
          for i = 1, #rooms._maps do
            if on_map(i) then selectors[i] = s end
          end
        end
        if not selectors[index] then return false end
        game.start_match(selectors[index], SEED)
      end
    end
    game.solo(true)
    pristine, current_map = nil, index
    return true
  end

  local function spot_of(mark, facing, sword)
    return { x = mark[1] + 8, y = mark[2] + 16 - FEET, facing = facing, sword = sword }
  end

  local function hold()
    held = true
    game.freeze()
  end

  ---------------------------------------------------------------- camera

  -- Where the view wants to be: on the player, a little ahead, never past
  -- the room's walls; a room smaller than the screen is simply centred.
  local function fit(target, low, size, view)
    if size <= view then return low + size / 2 end
    return math.max(low + view / 2, math.min(low + size - view / 2, target))
  end

  local function aim_camera(snap)
    local room, p = A.room, game.player(0)
    if not room or not p or not p.x then return end
    local vw, vh = game.view()
    local zoom = cam.zoom
    if A.whole_room then zoom = math.min(1, vw / room.w, vh / room.h) end     -- (for the tools: all of a room in one picture)
    local at, ahead = p, p.facing or 1
    if A.state == "won" and watch and watch.x then at, ahead = watch, watch.dir end     -- (a ghost that is being watched)
    -- (a room just larger than the screen has a `view`: all of it but some of the rock around
    -- it, so that the view stands still)
    local r = not A.whole_room and room.view or room
    local tx = fit(at.x + ahead * 20, r.x, r.w, vw / zoom)
    local ty = fit(at.y - 16, r.y, r.h, vh / zoom)
    -- (the hall is a house of floors, each a screen high: the view stays on the player's)
    local floor = A.room_id == "hub" and not A.whole_room and hall.floor_at(p.y)
    if floor then tx, ty = fit(at.x + ahead * 20, floor.left, floor.width, vw / zoom), hall.view_y(floor) end
    if A.card.wanted then
      -- all of the card leaves a band of the picture free: the player stands in it
      ty = math.max(p.y + vh / 2 - hud.BAND_LOW, math.min(p.y + vh / 2 - hud.BAND_HIGH, ty))
    elseif A.state == "won" and at == p then
      -- the result is written over the upper part of the picture: the player stands under it
      ty = math.min(ty, p.y + vh / 2 - hud.RESULT_FEET)
    end
    if snap then
      cam.x, cam.y = tx, ty
    elseif climb then
      -- up or down the stairs: a whole floor in a few ticks, arriving softly
      local k = 1 - climb.t / CLIMB
      cam.x, cam.y = cam.x + (tx - cam.x) * 0.1, ty + (climb.from - ty) * k * k
    else
      cam.x, cam.y = cam.x + (tx - cam.x) * 0.1, cam.y + (ty - cam.y) * 0.1
    end
    cam.far = math.max(math.abs(tx - cam.x), math.abs(ty - cam.y))
    -- whole screen pixels, so the mod's drawings never shimmer against the game's
    local scale = draw.unit() * zoom
    local x = math.floor((cam.x + fx.shake_x) * scale + 0.5) / scale
    local y = math.floor((cam.y + fx.shake_y) * scale + 0.5) / scale
    A.view = { x = x, y = y, zoom = zoom, vw = vw, vh = vh }
    game.set_camera(x, y, zoom)
  end

  ---------------------------------------------------------------- rooms

  -- Time limits of the five medals in ticks, best first, from the room's
  -- developer time (a room file may name any of them itself).
  function A.medals(room)
    local dev = room and room.dev
    if not dev then return nil end
    local function t(k) return math.floor(dev * k + 0.5) end
    return { dev, room.platinum or t(1.1), room.gold or t(1.3), room.silver or t(1.75), room.bronze or t(2.6) }
  end

  -- 5 developer ... 1 bronze, 0 none.
  function A.medal_for(room, ticks)
    local m = A.medals(room)
    if not m then return 0 end
    return (hud.reachable(m, ticks))
  end

  -- A room's best time: this session's, or the saved run's.
  local function time_of(id)
    local best = A.best[id]
    return best and best.ticks or store.ticks(id, rooms[id].hash)
  end

  local function begin_attempt(first)
    things.reset(A.room)
    fx.clear()
    A.tick, A.result, A.since, A.prize = 0, nil, 0, nil
    masks, poses, watch, A.watch, climb = {}, {}, nil, nil, nil
    released = false
    tier_shown = 5
    A.state = A.room_id == "hub" and "hub" or (first and "card" or "ready")
    if A.state == "hub" then hall.read(time_of, A.medal_for) end
    demo, card_up = nil, false
    if A.state == "card" and A.room.teach then
      local list, len = tape.unpack(A.room.teach)
      if list then
        demo = { list = list, len = len, t = 0, phase = "wait", wait = CARD_READ, mask = 0, at = {}, off = {}, marks = {}, attacks = false }
        for t = 1, len do
          if bit.band(list[t], ATTACK) ~= 0 then demo.attacks = true break end
        end
      end
    end
    A.demo = demo
    local c = A.card
    c.wanted = A.state == "card"
    if first then c.age = 0 end
    aim_camera(true)
  end

  -- Put the players into a room at once (no cover). Use A.go from play.
  --
  -- A room's first tick must not depend on what happened before: a tape only
  -- is its run from exactly the same start, in every session. So nothing is
  -- carried over. The whole game goes back to a saved state, and the players
  -- are placed from there:
  --   pristine     the room's map made ready: a new match on it, both players
  --                in the map's closets, and the ticks the game takes to fade
  --                the map's colours in. Kept while the game stays on the map.
  --   start_blob   the room's first tick: pristine, the players put on the
  --                room's marks, a few ticks for them to come to rest.
  -- Every tick on the way has its own fixed random seed. Loose swords, bodies,
  -- a death: whatever was left behind is gone with the old state.
  -- (What still differs from one time to the next is for the eye only: the
  -- game's particles, dust and the like, which have random numbers of their
  -- own and which Yule keeps out of what online players must share, and the
  -- colours the fade started from.)
  local function closet(feet) return { x = feet[1], y = feet[2] - FEET, facing = 1, sword = false } end

  local function rest()
    game.load(pristine)
    -- a wing with swords keeps them in a store (its "armory"): the room gets as
    -- many as it has `*` marks, laid where those are
    local armory, laid = rooms._maps[A.room.map].armory, nil
    if armory then
      laid = {}
      for i, m in ipairs(A.room.marks["*"] or {}) do laid[i] = { x = m[1] + 8, floor = m[2] + 16 } end
    end
    local ok, err = game.place(0, spots, laid, armory and armory[2])
    log("enter", A.room_id, ok, err)
    settling, settle = "rest", SETTLE_REST
  end

  function A.enter(id, launched)
    local room = assert(rooms[id], "no room " .. tostring(id))
    local marks = room.marks
    local right, left = marks[">"], marks["<"]
    local armed = room.sword ~= "no"
    local closets = rooms._maps[room.map].closets
    local door = id == "hub" and hall.door(back_from)
    spots = { [0] = door and { x = door.mid, y = door.floor - FEET, facing = 1, sword = armed }
      or right and spot_of(right[1], 1, armed) or spot_of(left[1], -1, armed) }
    spots[1] = marks.d and spot_of(marks.d[1], -1, true) or closet(closets[1])
    A.room, A.room_id, A.state = room, id, "settle"
    A.can_ghost = id ~= "hub" and not marks.d      -- (a dummy needs the second player itself)
    if room.map == current_map and pristine then
      rest()
    elseif open_map(room.map, launched) then
      game.place(0, { [0] = closet(closets[2]), [1] = closet(closets[1]) })     -- (this also ends the start countdown)
      settling, settle = "look", SETTLE_LOOK
    else
      mod.warn("the Arcade's maps are not installed (maps/arcade_*)")
      A.leave()
      return false
    end
    hold()                                -- the ticks to come are counted from the next one
    actor.posed = false
    cam.zoom = 1
    A.card.whole, A.card.thin, A.card.wanted = 0, 0, false
    game.read()
    aim_camera(true)
    return true
  end

  -- The room's first tick (a whole-game state), for the tests and the solver.
  function A.first_tick() return start_blob end

  -- Go to a room behind the cover.
  function A.go(id)
    local state = A.state
    if state == "off" or state == "boot" or state == "leaving" or not rooms[id] then return end
    save_ghost()
    pending = id
    if id == "hub" then back_from = A.room_id end
    A.state = "leaving"
    fx.shut()
    sound.enter()
  end

  -- Start the room over: back to its first tick, at once.
  function A.retry()
    local state = A.state
    if not start_blob or state == "off" or state == "boot" or state == "hub" or state == "leaving" or state == "settle" then return end
    save_ghost()
    game.load(start_blob)
    actor.posed = false                   -- the reload put player 1 back as well
    hold()
    game.read()
    begin_attempt()                       -- (the view is on the start at once, too)
    sound.again()
  end

  -- The floor under a spot, if the spot itself is free.
  local function floor_under(x, y)
    if game.solid(x, y - 6) then return nil end
    for fy = math.floor(y) - 5, math.floor(y) + 48 do
      if game.solid(x, fy) then return fy end
    end
    return nil
  end

  ---------------------------------------------------------------- tapes

  local function seed_for(tick) return SEED + tick * SEED_STEP end

  -- What the ghost needs of a player's state on one tick (see "the ghost").
  local function keep(p)
    return {
      x = p.x, y = p.y, prev_x = p.prev_x, prev_y = p.prev_y, sprite_index = p.sprite_index,
      has_sword = p.has_sword, anim_phase = p.anim_phase, action_blob = p.action_blob,
      state_blob = p.state_blob:sub(1, 192),                -- the rest is the player's two colours
    }
  end

  -- The room played by the mod itself, as fast as the game can, nothing drawn:
  --   A.sim_begin()             back to the room's first tick
  --   A.sim_tick(t, mask)       play tick t of a run with these buttons; returns
  --                             "won" or "dead" when the run ends on that tick
  --   A.sim_save(), A.sim_load(moment)   a moment of the run, to go back to
  --   A.sim_end()               leave the room on its first tick again
  -- Not used while playing: a mod cannot mute the game's own sounds, and a run
  -- played in an instant is all of its sounds at once. It is how the tests
  -- prove that a tape is its run, and how the developer's runs are found and
  -- their ghosts made (tools/arcade/solve.lua).
  function A.sim_begin()
    game.load(start_blob)
    things.reset(A.room)
    game.read()
  end

  function A.sim_tick(t, mask)
    game.seed(seed_for(t))
    game.press(0, mask)
    game.step()
    if not game.read() then return "dead" end
    local p = game.player(0)
    if things.update(p, true) then return "won" end
    if p.dead then return "dead" end
  end

  function A.sim_save() return { game.save(), things.save() } end

  function A.sim_load(moment)
    game.load(moment[1])
    things.load(moment[2])
    game.read()
  end

  function A.sim_end()
    game.load(start_blob)
    game.read()
    things.reset(A.room)
    actor.posed = false
  end

  -- Play a whole run from the room's first tick. `source` is a tape's list of
  -- masks (its last one is held on if the list is shorter than `limit`) or a
  -- function(tick, player) giving the mask for a tick. Returns the tick on
  -- which the run was finished (nil if it was not within `limit`), then the
  -- poses and the masks up to there; `light` skips the poses.
  function A.bake(source, limit, light)
    local out, played, finished_at = {}, {}, nil
    local list = type(source) == "table" and source or nil
    A.sim_begin()
    for t = 1, limit do
      local mask = list and (list[t] or list[#list]) or source(t, game.player(0))
      if not mask then break end
      played[t] = mask
      local ended = A.sim_tick(t, mask)
      if not light and game.pose(0) then out[t] = keep(game.pose(0)) end
      if ended == "won" then finished_at = t end
      if ended then break end
    end
    A.sim_end()
    return finished_at, out, played
  end

  local function ghost_path(id) return game.path(("ghosts/%s.txt"):format(id)) end

  -- The saved best run of a room, looked up once per session: its time and
  -- tape, and its ghost if the file is that same run's.
  local function recall(id)
    if checked[id] then return end
    checked[id] = true
    local room = rooms[id]
    local ticks, text = store.load(id, room.hash)
    if not ticks then return end
    local poses, n = ghost.unpack(ghost.load(ghost_path(id)), id, room)
    A.best[id] = { ticks = ticks, text = text, poses = n == ticks and poses or nil }
    log("recall", id, ticks, n == ticks and "with its ghost" or ("no ghost: " .. tostring(n)))
  end

  -- Writing a ghost's file takes a few milliseconds, so it waits for a quiet
  -- moment of the result screen (or for the player to move on).
  function save_ghost()
    local id = unsaved
    if not id then return end
    unsaved = nil
    local best = A.best[id]
    local ok, err = ghost.save(ghost_path(id), ghost.pack(id, rooms[id], best.ticks, best.poses))
    if not ok then mod.warn("could not save the ghost of " .. id .. ": " .. tostring(err)) end
  end

  local function win()
    local id, ticks = A.room_id, A.tick
    local before = A.best[id]
    local result = { ticks = ticks, before = before and before.ticks or nil, medal = A.medal_for(A.room, ticks) }
    result.record = not before or ticks < before.ticks
    if result.record then
      local text = tape.pack(masks, ticks)
      A.best[id] = { ticks = ticks, text = text, poses = poses }
      local ok, err = store.save(id, A.room.hash, ticks, text)
      if not ok then mod.warn("could not save the run: " .. tostring(err)) end
      unsaved = id
    end
    A.result, A.state, A.since, released = result, "won", 0, false
    things.splash()
    fx.flash(0.4, 8)
    fx.shake(2)
    sound.finish(result.medal)
    if result.medal > 0 then
      -- the medal is a sword that falls from above and sticks in the floor beside the player
      local p = game.player(0)
      local side = -(p.facing or 1)
      for _, dx in ipairs({ side * 13, -side * 13, 0 }) do
        local x = math.floor(p.x + dx) + 0.5
        local fy = floor_under(x, p.y)
        if fy then A.prize = { x = x, floor = fy, tier = result.medal } break end
      end
    end
    log("won", id, ticks, "medal", result.medal, result.record and "record" or "")
  end

  ---------------------------------------------------------------- the ghost

  -- The ghost is drawn by the game itself. Player 1 has nothing to do in a
  -- solo room (it stands in a sealed closet), so after every tick it is given
  -- the recorded state of the run being shown, tinted pale and see-through,
  -- and the game draws it like any player: sword, sword arm, idle bounce and
  -- all. Before the next tick it gets its own state back, field for field, so
  -- the game never computes anything with the ghost in the room.
  --
  -- Which run is shown is the player's choice (A.ghost), the same for every
  -- room and kept between sessions: their own best run, the developer's, or
  -- none. It is made on the result screen with left and right, and the ghost
  -- chosen there runs the room once more at once, to be watched: the view
  -- goes to the room's start, the ghost sets off when it is there, and the
  -- view follows it to the end and then comes back (`watch`: at, the tick of
  -- the result it was chosen on; from, the tick it set off; t and len, the tick
  -- of its run being shown and the run's length; x, y, dir, where it is and
  -- which way it goes; over, once it has faded).
  local GHOST_SKIN, GHOST_ALPHA = { 1, 1, 1 }, 0.42
  local GHOST_CLOTHES = { { 0.55, 0.57, 0.66 }, { 0.76, 0.54, 0.63 } }     -- the player's own run; the developer's

  local f32 = ghost.f32
  local tints = {}                         -- whose run and alpha step -> the two colours as the game stores them
  local function tint(whose, alpha)
    local step = math.floor(alpha * 32 + 0.5)
    local key = whose * 64 + step
    if not tints[key] then
      local a, c = f32(step / 32), GHOST_CLOTHES[whose]
      tints[key] = f32(GHOST_SKIN[1]) .. f32(GHOST_SKIN[2]) .. f32(GHOST_SKIN[3]) .. a .. f32(c[1]) .. f32(c[2]) .. f32(c[3]) .. a
    end
    return tints[key]
  end

  -- The developer's run of a room: a ghost file that comes with the mod
  -- (dev/<room>.txt, written by tools/arcade/solve.py), read when first wanted.
  local dev_runs = {}
  local function dev_run(id)
    if dev_runs[id] == nil then
      dev_runs[id] = ghost.unpack(ghost.load(game.path(("dev/%s.txt"):format(id))), id, rooms[id]) or false
    end
    return dev_runs[id] or nil
  end

  -- The run that is raced in this room, if there is one.
  local function raced()
    if A.ghost == 1 then
      local best = A.best[A.room_id]
      return best and best.poses
    elseif A.ghost == 2 then
      return dev_run(A.room_id)
    end
  end

  local function choose_ghost(step)
    A.ghost, A.ghost_at = (A.ghost - 1 + step) % 3 + 1, A.clock
    store.set_note("ghost", A.ghost)
    local g = raced()
    watch = g and { at = A.since, t = 0, len = #g, dir = spots[0].facing } or nil
    A.watch = watch
    sound.pick(A.ghost)
  end

  local function unpose()
    if not actor.posed then return end
    game.set_pose(1, actor.parked)
    actor.posed = false
  end

  local look = {}
  local function pose_ghost()
    local state = A.state
    if not A.can_ghost or not (state == "ready" or state == "run" or state == "won" or state == "dead") then return end
    local g = raced()
    if not g then return end
    local t = A.tick + ((state == "won" or state == "dead") and A.since or 0)
    local w = state == "won" and watch
    if w then
      local waited = A.since - w.at
      if not w.from and (waited >= WATCH_WAITS or (waited >= 6 and cam.far < WATCH_NEAR)) then w.from = A.since end
      t = w.from and A.since - w.from or 0
      w.t = t
    end
    t = math.max(1, t)
    local fade = 1
    if t > #g then
      fade = 1 - (t - #g) / 30
      t = #g
    end
    local own = game.pose(1)
    if fade <= 0 or not own then
      if w and not w.over then
        -- the view goes back to the player, the result is written again
        w.over, w.x, A.watch, A.ghost_at = true, nil, nil, A.clock
      end
      return
    end
    local p = g[t]
    if w and not w.over then
      local dx = t > 1 and p.x - g[t - 1].x or 0
      w.x, w.y, w.dir = p.x, p.y, dx > 0.2 and 1 or (dx < -0.2 and -1 or w.dir)
    end
    look.x, look.y, look.prev_x, look.prev_y = p.x, p.y, p.prev_x, p.prev_y
    look.sprite_index, look.has_sword, look.anim_phase = p.sprite_index, p.has_sword, p.anim_phase
    look.action_blob = p.action_blob
    look.state_blob = p.state_blob .. tint(A.ghost, GHOST_ALPHA * fade)
    actor.parked, actor.posed = own, true
    game.set_pose(1, look)
  end

  ---------------------------------------------------------------- the teacher

  -- On a room's card the room is shown being done: the player's own character
  -- plays the room's route (rooms.lua: `teach`, a tape made by
  -- tools/arcade/solve.py from the route in the room's file), live, with every
  -- egg, sound and particle of a real run, and the buttons it holds are drawn
  -- over its head (lib/hud.lua). The teacher's phases:
  --   wait   the whole card is up, the teacher stands at the start
  --   play   the card has drawn back to its strips; the tape runs
  --   stay   at the end of its run it stands a moment
  --   back   the cover closes over the room, which goes back to its first tick
  -- and so on, until a press of the player's: that takes the room back to its
  -- first tick and waits for them.
  -- The buttons the teacher holds from this tick on. For the picture of them:
  -- when each was pressed and let go, and where a jump or an attack was
  -- pressed the buttons of that moment stay hanging in the air as a mark.
  local function teacher_holds(mask)
    local d, was = demo, demo.mask
    d.mask = mask
    if mask == was then return end
    for b = 0, 5 do
      local button = bit.lshift(1, b)
      local now, before = bit.band(mask, button) ~= 0, bit.band(was, button) ~= 0
      if now and not before then d.at[button] = A.clock
      elseif before and not now then d.off[button] = A.clock end
    end
    local p = A.player
    if p and #d.marks < MARKS and bit.band(mask, bit.bnot(was), ATTACK + JUMP) ~= 0 then
      d.marks[#d.marks + 1] = { x = p.x, y = p.y, mask = mask }
    end
  end

  -- The card slides: all of it is in while it is read, only its strips while
  -- the teacher shows the room, nothing once the room is the player's.
  local function slide_card()
    local c, d = A.card, demo
    local up = A.state == "card"
    c.wanted = up and not (d and (d.phase == "play" or d.phase == "stay" or (d.phase == "wait" and d.wait <= CARD_LEAVES)))
    local whole, thin = c.wanted and 1 or 0, up and 1 or 0
    c.whole, c.thin = c.whole + (whole - c.whole) * 0.32, c.thin + (thin - c.thin) * 0.32
    if math.abs(whole - c.whole) < 0.03 then c.whole = whole end
    if math.abs(thin - c.thin) < 0.03 then c.thin = thin end
    if up then
      c.age = c.age + 1
      local room, best = A.room, A.best[A.room_id]
      sound.card(c.age, #(room.name or A.room_id), room.dev and (best and A.medal_for(room, best.ticks) or 0))
    end
  end

  -- One tick of a card. Holds the game still except while the teacher runs.
  function teach()
    local d = demo
    if not d then hold() return end
    if d.phase == "play" then return end
    hold()
    if d.phase == "wait" then
      d.wait = d.wait - 1
      if d.wait <= 0 and card_up then d.phase = "play" end
    elseif d.phase == "stay" then
      d.wait = d.wait - 1
      if d.wait <= 0 then
        d.phase = "back"
        fx.shut()
      end
    elseif fx.covered() then            -- "back": once more from the top
      game.load(start_blob)
      actor.posed = false
      game.read()
      things.reset(A.room)
      fx.clear()
      fx.open()
      sound.hush()
      d.t, d.phase, d.wait, d.marks = 0, "wait", CARD_AGAIN, {}
      aim_camera(true)
    end
  end

  ---------------------------------------------------------------- the hall's stairs

  -- From one stairwell to another floor's: the player stands there at once, and
  -- the game is held still while the view follows (see the camera).
  local function take_stairs(from, to)
    local p = game.player(0)
    fx.burst(p.x, from.floor - 1, 6, DUST)
    game.place(0, { [0] = { x = to.mid, y = to.floor - FEET, facing = 1 } })
    game.read()
    hall.arrive(to, A.clock)
    climb = { from = cam.y, t = 0, to = to }
    sound.stairs(to.level > from.level)
    hold()
  end

  ---------------------------------------------------------------- per tick

  -- Requests from outside (keys bound in main.lua).
  function A.ask_retry() want_retry = true end
  function A.ask_back() want_back = true end

  -- The match has (re)started on our map: everything begins in the hall.
  local function boot()
    save_ghost()
    A.state, A.room, A.room_id, pending, start_blob, back_from = "boot", nil, nil, nil, nil, nil
    pristine, current_map = nil, nil
    actor.posed = false
    local kept = tonumber(store.note("ghost"))
    A.ghost = (kept == 2 or kept == 3) and kept or 1
    fx.shut(true)
  end

  -- Before the game's own update. Holds the game still when the state calls for it.
  function A.before()
    local launched = false
    if A.state == "off" then
      if not wanted or not game.read() then return end
      wanted, launched = false, true
      boot()
    end
    unpose()
    if not game.read() then return end
    held = false
    game.mark()
    A.clock = A.clock + 1
    A.player = game.player(0)
    fx.tick()
    sound.tick()
    things.tick(A.clock)
    local raw = game.buttons()
    local buttons = bit.band(raw, ACTION)

    -- the match was started over (F5): the game is counting down again
    if A.state ~= "boot" and game.countdown() > 0 then boot() end

    -- a run that was paused starts over: a pause is time to think, and a way
    -- to put a press on an exact tick
    if paused then
      paused = false
      if A.state == "run" then want_retry = true end
    end

    -- the menu button, in a room: a press starts over, holding it leads back to the hall
    -- (where it is the game's own again, but not before it was let go: the hold
    -- that led there must not open the pause menu on arriving)
    local menu = bit.band(raw, MENU) ~= 0
    if not menu then menu_free = true end
    if menu and A.state ~= "hub" and A.state ~= "boot" then
      menu_free = false
      A.menu_held = A.menu_held + 1
      if A.menu_held == 1 then want_retry = true
      elseif A.menu_held == A.HOLD_TO_LEAVE then want_back = true
      elseif A.menu_held % 10 == 0 and A.menu_held < A.HOLD_TO_LEAVE then sound.hold(A.menu_held / 10) end
      -- what holding it does is seen coming: the cover that will close over the room leans in
      fx.lean(0.6 * math.max(0, math.min(1, (A.menu_held - A.HOLD_SHOWS) / (A.HOLD_TO_LEAVE - A.HOLD_SHOWS))))
    else
      A.menu_held = 0
    end
    if want_back then
      want_back = false
      if A.state ~= "hub" then A.go("hub") end
    end
    if want_retry then
      want_retry = false
      A.retry()
    end

    local state = A.state
    if state == "boot" then
      if not A.enter("hub", launched) then return end
    elseif state == "leaving" then
      hold()
      if fx.covered() then
        A.enter(pending)
        pending = nil
      end
    elseif state == "settle" then
      if settle > 0 then
        game.seed(seed_for(-settle))
        settle = settle - 1
      elseif settling == "look" then
        hold()
        game.pin_clock(SEED)
        pristine = game.save()
        rest()
      else
        hold()
        game.pin_clock(SEED)
        start_blob = game.save()
        recall(A.room_id)
        begin_attempt(true)
        fx.open()
      end
    elseif state == "card" then
      if fx.uncovered() then card_up = true end
      if buttons == 0 then released = true
      elseif released and card_up then
        -- any button: the room is the player's, from its first tick
        fx.open()
        A.retry()
        fx.flash(0.22, 5)
        sound.yours()
      end
      if A.state == "card" then teach() end
    elseif state == "ready" then
      -- the run starts on the first press after every button was let go
      A.since = A.since + 1
      if buttons == 0 then released = true
      elseif released then A.state = "run" end
      if A.state == "ready" then hold() end
    elseif state == "won" then
      A.since = A.since + 1
      hold()
      if A.since == A.GHOST_SAVED then save_ghost() end
      if A.prize and A.since == A.PRIZE_LANDS then
        local z = A.prize
        fx.shake(3)
        fx.ring(z.x, z.floor, 2, 14, 12)
        fx.burst(z.x, z.floor - 1, 12, { speed_lo = 0.6, speed_hi = 2.2, up = 0.7, life_lo = 12, life_hi = 24, arc_from = math.pi, arc_to = math.pi * 2 })
        sound.prize(z.tier, A.result.record and A.result.before ~= nil)
      end
      if buttons == 0 then released = true
      elseif released and A.since > 14 then
        if bit.band(buttons, JUMP) ~= 0 then A.retry()
        elseif bit.band(buttons, ATTACK) ~= 0 then A.go(A.room.next or "hub")
        elseif A.since > A.PROMPTS then
          if bit.band(buttons, DOWN) ~= 0 then A.go("hub")
          elseif A.can_ghost and bit.band(buttons, LEFT + RIGHT) ~= 0 then
            released = false               -- (one step a press)
            choose_ghost(bit.band(buttons, RIGHT) ~= 0 and 1 or -1)
          end
        end
      end
    elseif state == "dead" then
      A.since = A.since + 1
      if buttons == 0 then released = true end
      if A.since > 45 or (released and A.since > 12 and buttons ~= 0) then A.retry() end
    elseif state == "hub" then
      if climb and climb.t >= CLIMB then climb = nil end
      if climb then
        hold()
        climb.t = climb.t + 1
        if climb.t == CLIMB then fx.burst(climb.to.mid, climb.to.floor - 1, 5, DUST) end
      else
        -- up at a door goes in; up or down at the stairwell leads to the floor above or below
        local door, stairs = hall.update(game.player(0), A.clock, A.view)
        local up = bit.band(buttons, UP) ~= 0
        if bit.band(buttons, UP + DOWN) == 0 then released = true
        elseif released and door and up then
          released = false
          if door.set.open then A.go(door.id) else hall.refuse(door, A.clock) end
        elseif released and stairs then
          local to = hall.stairs[stairs.level + (up and 1 or -1)]
          if to then
            released = false
            take_stairs(stairs, to)
          end
        end
      end
    end

    slide_card()

    -- the buttons the game gets on this tick
    state = A.state
    if state == "run" then
      mask_now = buttons
      game.seed(seed_for(A.tick + 1))
    elseif state == "card" and demo and demo.phase == "play" then
      mask_now = demo.list[demo.t + 1] or demo.list[demo.len]
      teacher_holds(mask_now)
      game.seed(seed_for(demo.t + 1))
    elseif state == "hub" then
      mask_now = bit.band(raw, menu_free and ACTION + MENU or ACTION)     -- in the hall the menu button is the game's own (pause)
    else
      mask_now = 0
    end
    game.press(0, mask_now)
    if held then aim_camera(false) end
  end

  -- After the game's own update, or after the moment it would have run.
  function A.after()
    if A.state == "off" or A.state == "boot" then return end
    if not held and game.ticked() then      -- (a paused game does not tick either)
      if not game.read() then return end
      A.player = game.player(0)
      if A.state == "run" then
        A.tick = A.tick + 1
        local p = game.player(0)
        masks[A.tick], poses[A.tick] = mask_now, keep(game.pose(0))
        if things.update(p) then
          win()
        elseif p.dead then
          A.state, A.since, released = "dead", 0, false
          fx.shake(3)
          log("dead", A.room_id, A.tick)
        else
          -- a medal whose time has just run out drops off the clock
          local medals = A.medals(A.room)
          local tier = medals and A.view and hud.reachable(medals, A.tick + 1)
          if tier and tier < tier_shown then
            local v = A.view
            fx.chunk("arcade", hud.sword_cell(tier_shown), v.x - 18, v.y - v.vh / 2 + 29, { vx = fx.range(-0.5, 0.5), vy = -1.3, spin = fx.range(-14, 14), life = 46 })
            tier_shown = tier
            sound.slip()
          end
        end
      elseif A.state == "card" and demo and demo.phase == "play" then
        -- the teacher's run: the same rules as the player's, and no clock
        demo.t = demo.t + 1
        local p = game.player(0)
        local there = things.update(p)
        if there or p.dead or demo.t >= demo.len + 20 then
          demo.phase, demo.wait = "stay", TEACHER_STAYS
          teacher_holds(0)
          if there then
            things.splash()
            fx.shake(1)
            sound.finish()
          end
        end
      end
      aim_camera(false)
    elseif not held and A.state == "run" then
      paused = true                         -- (the game's own pause key: it stands still, in play)
    end
    pose_ghost()
  end

  function A.leave()
    if A.state == "off" then return end
    save_ghost()
    if game.in_match() then unpose() else actor.posed = false end
    A.state, A.room, A.room_id, A.view, start_blob, pending = "off", nil, nil, nil, nil, nil
    pristine, current_map = nil, nil
    fx.open(true)
    sound.hush()
    game.free_camera()
    game.solo(false)
  end

  ---------------------------------------------------------------- per frame

  -- The medal sword: falls, sticks in the floor point down, quivers.
  local SWORD_DOWN, HALF_BLADE = 90, 5.5
  local function draw_prize()
    local z = A.prize
    if not z or A.state ~= "won" or A.since < A.PRIZE_FALLS then return end
    local tip_y, lean = z.floor + 4, 0
    if A.since < A.PRIZE_LANDS then
      local k = (A.since - A.PRIZE_FALLS) / (A.PRIZE_LANDS - A.PRIZE_FALLS)
      tip_y = tip_y - 150 * (1 - k * k)
    else
      local q = A.since - A.PRIZE_LANDS
      lean = 15 * math.exp(-q / 10) * math.sin(q * 0.85)
    end
    local a = math.rad(lean)
    draw.sprite("arcade", hud.sword_cell(z.tier), z.x - math.sin(a) * HALF_BLADE, tip_y - math.cos(a) * HALF_BLADE, { angle = SWORD_DOWN + lean })
    if A.since >= A.PRIZE_LANDS and (A.clock % 50) < 8 then draw.sprite("misc", 36, z.x + 1, z.floor - 9) end
  end

  function A.frame()
    if A.state == "off" then return end
    if not game.in_match() then A.leave() return end      -- back in the menus
    if not game.playing() then                            -- behind the pause menu: what a mod draws would lie over it
      if A.state == "run" then paused = true end
      return
    end
    if not A.view then return end
    if not draw.begin(A.view) then return end
    local room, state = A.room, A.state
    if state == "hub" then
      hall.draw(A)
    elseif room and state ~= "settle" and state ~= "leaving" and state ~= "boot" then
      things.draw(A.clock)
      draw_prize()
    end
    fx.draw()
    if A.debug and room then
      draw.rect(room.x, room.y, room.w, 1, 1, 0, 0, 0.8)
      draw.rect(room.x, room.y + room.h - 1, room.w, 1, 1, 0, 0, 0.8)
      draw.rect(room.x, room.y, 1, room.h, 1, 0, 0, 0.8)
      draw.rect(room.x + room.w - 1, room.y, 1, room.h, 1, 0, 0, 0.8)
    end
    if A.hud ~= false then hud.draw(A) end
    fx.draw_screen()
    if A.hud ~= false then hud.card(A) end      -- (over the cover: the room changes behind its card)
    draw.finish()
  end

  return A
end
