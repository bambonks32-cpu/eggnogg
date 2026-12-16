-- Developer runs, found by search. Runs inside the game as a test script:
-- tools/arcade/solve.py puts the rooms to solve (JOBS, each with its routes),
-- the seconds to spend on each (BUDGET) and a random seed (SEED) in front of
-- this file.
--
-- For every room:
--   1. First runs: each of the room's routes, played by a small interpreter,
--      the run found last time (lib/rooms.lua has its tape) and, after a change
--      to the room, the run of its last version. The best of them is where the
--      search starts.
--   2. Search: small random changes to the run's buttons (a press moved,
--      shortened, added, taken out; ticks cut), each tried in the game. While
--      no run has finished the room, a change stays if it gets the player
--      closer to the next egg (or the cup); after that, if the run still
--      finishes and is faster, or as fast with fewer button changes: the
--      result is quick, and clean enough to learn from.
--   3. The result: time and tape (solved_<room>.txt) and what the run looked
--      like (solved_<room>.ghost.txt) in the mod's folder, where solve.py
--      collects them.
--
-- Trying a change means playing the run again from the change on. Moments of
-- the best run are kept every few ticks (whole-game states), so a try starts
-- from the last one before its first changed tick.
--
-- Half of the tries are "anchored": after the changed ticks, the rest of the
-- best run is not played tick for tick but place for place. Each later change
-- of buttons comes when the player is where it was at that change in the best
-- run (a press of a few ticks keeps its length instead). So a jump made three
-- ticks earlier, or a jump left out, does not throw off every jump after it:
-- without this the search cannot get rid of a wasted move in the middle of a run.
--
-- A route is a list of steps, each "buttons, how long":
--   right jump for 2          these buttons for 2 ticks
--   right until col 12        ... until the player has passed column 12 of the
--                             room's drawing (0 = its left edge, fractions are
--                             fine), going the way the buttons point; or say
--                             which way: "until col> 12", "until col< 12"
--   right until land          ... until the player stands on ground (at least one tick)
--   right until air           ... until the player has left the ground
--   right until fall          ... until the player is in the air and moving down
--   right until above 4       ... until the player is above row 4 of the drawing
--   right until below 4       ... until the player is below it
--   right until eggs 2        ... until only 2 eggs are left
--   right until unarmed       ... until the sword has left the hand ("until sword": is back)
--   right                     to the end of the run
-- Buttons: right left up down jump attack, or "wait" for none.

return function(dev)
  local bit = require("bit")
  local A, game, tape, ghost, rooms, things = dev.arcade, dev.game, dev.tape, dev.ghost, dev.rooms, dev.things
  local CMD = game.CMD
  local CELL = 16
  local LIMIT = 3600                      -- ticks: no room takes a developer a minute
  local SLACK, STUCK = 120, 600           -- ticks a route is followed in its last step, and in any other, before it is given up
  local K = 16                            -- ticks between two kept moments of the best run
  local SHORT = 4                         -- a stretch of buttons up to this long is a press: an anchored try keeps its length
  local FAR = 10000                       -- an egg still to pop counts as this many pixels to go
  local rnd = math.random

  ---------------------------------------------------------------- routes

  local BUTTON = { right = CMD.right, left = CMD.left, up = CMD.up, down = CMD.down, jump = CMD.jump, attack = CMD.attack, wait = 0 }

  local UNTIL = {
    col = function(s, p, room)
      local x = room.x + s.value * CELL
      if s.dir > 0 then return p.x >= x end
      return p.x <= x
    end,
    land = function(_, p, _, ticks_in) return p.grounded and ticks_in > 0 end,
    air = function(_, p) return not p.grounded end,
    fall = function(_, p) return not p.grounded and (p.vy or 0) > 0 end,
    above = function(s, p, room) return p.y <= room.y + s.value * CELL end,
    below = function(s, p, room) return p.y >= room.y + s.value * CELL end,
    eggs = function(s) return things.left <= s.value end,
    unarmed = function(_, p) return not p.sword end,
    sword = function(_, p) return p.sword end,
  }
  UNTIL["col>"], UNTIL["col<"] = UNTIL.col, UNTIL.col
  local NEEDS_VALUE = { col = true, ["col>"] = true, ["col<"] = true, above = true, below = true, eggs = true }

  local function parse(text)
    local words = {}
    for w in text:gmatch("%S+") do words[#words + 1] = w end
    local step, i = { mask = 0, text = text }, 1
    while BUTTON[words[i]] do
      step.mask = bit.bor(step.mask, BUTTON[words[i]])
      i = i + 1
    end
    local kind, what, value = words[i], words[i + 1], tonumber(words[i + 2])
    if kind == "for" then
      step.ticks = tonumber(what) or error("route step without a number of ticks: " .. text)
      step.done = function(s, _, _, ticks_in) return ticks_in >= s.ticks end
    elseif kind == "until" then
      step.done = UNTIL[what] or error("route step with an unknown condition: " .. text)
      if NEEDS_VALUE[what] then step.value = value or error("route step without a number: " .. text) end
      step.dir = (what == "col<" or (what == "col" and bit.band(step.mask, CMD.left) ~= 0)) and -1 or 1
    elseif kind then
      error("route step not understood: " .. text)
    end
    return step
  end

  -- The buttons of a route, tick by tick, for A.bake. `trace` gets a line per
  -- finished step: where the player was, and when.
  local function follow(steps, room, trace)
    local route = {}
    for i, text in ipairs(steps) do route[i] = parse(text) end
    local at, ticks_in = 1, 0
    return function(tick, p)
      local step = route[at]
      while step and step.done and step.done(step, p, room, ticks_in) do
        trace[#trace + 1] = ("      %-28s done at tick %3d, col %5.2f row %5.2f"):format(step.text, tick - 1, (p.x - room.x) / CELL, (p.y - room.y) / CELL)
        at, ticks_in = at + 1, 0
        step = route[at]
      end
      ticks_in = ticks_in + 1
      if not (step and step.ticks) and ticks_in > ((not step or at == #route) and SLACK or STUCK) then
        trace[#trace + 1] = ("      %-28s given up at tick %3d, col %5.2f row %5.2f"):format(step and step.text or "(after the last step)", tick - 1, (p.x - room.x) / CELL, (p.y - room.y) / CELL)
        return nil
      end
      return step and step.mask or 0
    end
  end

  ---------------------------------------------------------------- changes

  local function changes(list, n)
    local c = 0
    for t = 2, n do if list[t] ~= list[t - 1] then c = c + 1 end end
    return c
  end

  -- Buttons worth trying on their own (a random mix is nearly always nonsense).
  local TRY = {}
  for _, b in ipairs({ "wait", "right", "left", "right jump", "left jump", "jump", "down", "up", "attack",
    "right down", "left down", "right down jump", "left down jump", "right attack", "left attack",
    "right up", "left up", "up attack", "down attack", "right up attack", "left up attack", "down jump" }) do
    TRY[#TRY + 1] = parse(b).mask
  end
  local BITS = { CMD.attack, CMD.jump, CMD.right, CMD.left, CMD.down, CMD.up }

  -- One random change to list[1..n]. Returns the new list and its length, or
  -- nil; and true if the change moves everything after it in time.
  local function change(list, n)
    local out = {}
    for t = 1, n do out[t] = list[t] end
    local borders = {}                    -- the ticks on which the buttons change
    for t = 2, n do if list[t] ~= list[t - 1] then borders[#borders + 1] = t end end
    local kind = rnd(100)
    if kind <= 30 then
      -- a press or a release a few ticks earlier or later
      if #borders == 0 then return nil end
      local b, s = borders[rnd(#borders)], rnd(4)
      if rnd(2) == 1 then
        for t = b, math.min(n, b + s - 1) do out[t] = list[b - 1] end
      else
        for t = math.max(1, b - s), b - 1 do out[t] = list[b] end
      end
      return out, n
    elseif kind <= 45 then
      -- a whole stretch of buttons a few ticks earlier or later
      if #borders < 2 then return nil end
      local i, s = rnd(#borders - 1), rnd(4)
      local a, b = borders[i], borders[i + 1]             -- the stretch is ticks a .. b - 1
      if rnd(2) == 1 then
        for t = a, math.min(n, b + s - 1) do out[t] = t < a + s and list[a - 1] or list[a] end
      else
        for t = math.max(1, a - s), b - 1 do out[t] = t < b - s and list[a] or list[b] end
      end
      return out, n
    elseif kind <= 57 then
      -- a few ticks cut out (everything after comes sooner)
      local k, at = rnd(3), rnd(n)
      if n - k < 2 then return nil end
      for t = at, n - k do out[t] = list[t + k] end
      for t = n - k + 1, n do out[t] = nil end
      return out, n - k, true
    elseif kind <= 63 then
      -- a tick or two played twice (everything after comes later)
      local k, at = rnd(2), rnd(n)
      for t = n, at, -1 do out[t + k] = list[t] end
      return out, n + k, true
    elseif kind <= 78 then
      -- other buttons for a short while
      local at, len, mask = rnd(n), rnd(12), TRY[rnd(#TRY)]
      for t = at, math.min(n, at + len - 1) do out[t] = mask end
      return out, n
    elseif kind <= 90 then
      -- one button more or less for a short while
      local at, len, b, on = rnd(n), rnd(10), BITS[rnd(#BITS)], rnd(2) == 1
      for t = at, math.min(n, at + len - 1) do
        out[t] = on and bit.bor(list[t], b) or bit.band(list[t], bit.bnot(b))
      end
      return out, n
    else
      -- a stretch of buttons taken out: the ones before it go on
      if #borders == 0 then return nil end
      local i = rnd(#borders)
      local a, b = borders[i], borders[i + 1] or n + 1
      for t = a, b - 1 do out[t] = list[a - 1] end
      return out, n
    end
  end

  -- How far the player is from being done: eggs left, then the way to the
  -- nearest one (or to the cup). Only used while no run finishes the room.
  local function to_go(p)
    local near = 0
    if things.left > 0 then
      near = math.huge
      for _, e in ipairs(things.eggs) do
        if e.alive then near = math.min(near, math.abs(e.x - p.x) + math.abs(e.y - p.y)) end
      end
    elseif things.goal then
      near = math.abs(things.goal.x - p.x) + math.abs(things.goal.y - p.y)
    end
    return things.left * FAR + near
  end

  ---------------------------------------------------------------- one room

  local function solve(job)
    local id = job.id
    local room = rooms[id]
    if not room then dev.log(id .. ": NO SUCH ROOM") return end
    A.go(id)
    dev.wait_until(function() return A.room_id == id and (A.state == "card" or A.state == "ready") end, 2000)
    dev.wait(5)

    -- The best run so far: best[1..n], finishing on tick n (`won`) or, while
    -- none does, cut off at tick n having come as close as `low`.
    local best, n, won, low, c
    local moments, valid = {}, 0          -- moments[k]: the best run after tick k * K; right up to k = valid
    local played = 0                      -- ticks simulated, for the report
    local bx, by = {}, {}                 -- where the best run's player is after each tick ([0]: before the first)
    local tx, ty = {}, {}                 -- the same for the run being tried, from its first played tick on
    local borders                         -- the ticks on which the best run's buttons change

    -- A whole run from the room's first tick: the tick it finishes on, or nil and how close it came.
    local function whole(list, len)
      local lowest = math.huge
      A.sim_begin()
      for t = 1, len do
        local ended = A.sim_tick(t, list[t])
        if ended == "won" then return t end
        if ended then break end
        lowest = math.min(lowest, to_go(game.player(0)))
      end
      return nil, lowest
    end

    local function offer(list, len, name)
      if not list or len < 2 then return end
      local at, lowest = whole(list, len)
      dev.log(("%s: %s: %s"):format(id, name, at and ("finishes on tick " .. at) or
        ("does not finish (%d ticks, %d eggs left, %.0f px to go)"):format(len, math.floor(lowest / FAR), lowest % FAR)))
      local better
      if at then better = not won or at < n or (at == n and changes(list, at) < changes(best, n))     -- (as fast: the plainer one)
      else better = not won and (not low or lowest < low) end
      if better then
        best, n, won, low = {}, at or len, at ~= nil, lowest
        for t = 1, n do best[t] = list[t] end
      end
      return at
    end

    local route_ticks, teach            -- the fastest route's time; the first route that finishes, as a tape
    for i, steps in ipairs(job.routes or {}) do
      local trace = {}
      local _, _, masks = A.bake(follow(steps, room, trace), LIMIT, true)
      local at = offer(masks, #masks, "route " .. i)
      for _, line in ipairs(trace) do dev.log(line) end
      if at and not teach then teach = tape.pack(masks, at) end
      if at and (not route_ticks or at < route_ticks) then route_ticks = at end
    end
    if room.tape then offer(tape.unpack(room.tape), room.solved, "the run found last time") end
    -- a run of the room as it was before a change: often still a run, or nearly one
    if job.old then
      local list, len = tape.unpack(job.old)
      offer(list, len, "the run of the room's last version")
    end
    if not best then dev.log(id .. ": NOTHING TO START FROM (give the room a route)") return end
    c = changes(best, n)

    -- The game at kept moment k of the best run (made on the way if need be).
    local function reach(k)
      if valid >= k then
        A.sim_load(moments[k].moment)
        return moments[k].low
      end
      local m = moments[valid]
      A.sim_load(m.moment)
      local lowest = m.low
      for t = valid * K + 1, k * K do
        A.sim_tick(t, best[t])
        played = played + 1
        if not won then lowest = math.min(lowest, to_go(game.player(0))) end
        if t % K == 0 then moments[t / K] = { moment = A.sim_save(), low = lowest } end
      end
      valid = k
      return lowest
    end

    -- Is the player, at (x, y), where the best run changed its buttons on tick
    -- b? `a` is the tick of the change before it, `since` the tick the buttons
    -- held now came on, `t` the tick about to be played.
    local function arrived(a, b, since, t, x, y)
      local len = b - a
      if len <= SHORT then return t - since >= len end
      local ax, ay = bx[b - 1], by[b - 1]
      local dx, dy = ax - bx[a - 1], ay - by[a - 1]
      local along_x = math.abs(dx) >= math.abs(dy)
      local way = (along_x and dx or dy) > 0 and 1 or -1
      local at = along_x and ax or ay
      if math.abs(dx) < 1 and math.abs(dy) < 1 then return t - since >= len end
      -- a place only counts if the best run came to it once: on the tick of the change
      for u = a - 1, b - 2 do
        if ((along_x and bx[u] or by[u]) - at) * way >= 0 then return t - since >= len end
      end
      return ((along_x and x or y) - at) * way >= 0 or t - since >= len * 2 + 30
    end

    -- Play a changed run from its first changed tick. Returns the tick it
    -- finishes on (within the best run's time) or nil, how close it came, the
    -- kept moment it started from, and the buttons played (the changed run
    -- itself, unless `anchored`: then everything after the last changed tick is
    -- the rest of the best run, each change of buttons made in its place rather
    -- than on its tick); nothing if it changes nothing.
    local function try(cand, len, anchored)
      local d, e
      for t = 1, n do
        if (cand[t] or cand[len]) ~= best[t] then d, e = d or t, t end
      end
      if not d then return end
      local k = math.floor((d - 1) / K)
      local lowest = reach(k)
      local out, j, cur, since = cand, nil, nil, nil
      if anchored then
        out = {}
        for t = 1, e do out[t] = cand[t] or cand[len] end
        j = 1
        while borders[j] and borders[j] <= e + 1 do j = j + 1 end
        cur, since = best[e + 1], borders[j - 1] or 1
      end
      local p = game.player(0)
      for t = k * K + 1, n do
        local mask = cand[t] or cand[len]
        if anchored and t > e then
          local b = borders[j]
          if b and arrived(borders[j - 1] or 1, b, since, t, p.x, p.y) then cur, since, j = best[b], t, j + 1 end
          mask = cur
          out[t] = mask
        end
        local ended = A.sim_tick(t, mask)
        played = played + 1
        if ended == "won" then return t, lowest, k, out end
        if ended then break end
        p = game.player(0)
        tx[t], ty[t] = p.x, p.y
        if not won then lowest = math.min(lowest, to_go(p)) end
      end
      return nil, lowest, k, out
    end

    -- The best run is new from kept moment k on: its places (as just played by
    -- try, up to tick m) and the ticks its buttons change on.
    local function settle(k, m)
      for t = k * K + 1, m do bx[t], by[t] = tx[t] or bx[t], ty[t] or by[t] end
      borders = {}
      for t = 2, n do if best[t] ~= best[t - 1] then borders[#borders + 1] = t end end
    end

    -- where the run to start from goes, tick by tick
    A.sim_begin()
    moments[0] = { moment = A.sim_save(), low = math.huge }
    do
      local p = game.player(0)
      bx[0], by[0] = p.x, p.y
      for t = 1, n do
        if A.sim_tick(t, best[t]) then break end
        p = game.player(0)
        tx[t], ty[t] = p.x, p.y
      end
      settle(0, n)
      A.sim_load(moments[0].moment)
    end
    local first, first_won = n, won
    local started, slice = os.clock(), os.clock()
    local tried, kept, last_gain, solved_after = 0, 0, 0, won and 0 or nil
    local anchored_tries, anchored_kept = 0, 0
    while os.clock() - started < BUDGET do
      local cand, len, shifts = change(best, n)
      if cand and rnd(4) == 1 then                                         -- now and then two changes at once
        local shifts2
        cand, len, shifts2 = change(cand, len)
        shifts = shifts or shifts2
      end
      if cand then
        tried = tried + 1
        local anchored = not shifts and rnd(2) == 1
        if anchored then anchored_tries = anchored_tries + 1 end
        local at, lowest, k
        at, lowest, k, cand = try(cand, len, anchored)
        if anchored and cand then len = #cand end
        local better = false
        if at then
          local cc = changes(cand, math.min(at, len))
          better = not won or at < n or cc < c or (cc == c and rnd(3) == 1)
        elseif k and not won then
          better = lowest < low or (lowest == low and rnd(3) == 1)
        end
        if better then
          if anchored then anchored_kept = anchored_kept + 1 end
          local faster = at and (not won or at < n)
          local m = at or n
          for t = len + 1, m do cand[t] = cand[len] end
          for t = m + 1, len do cand[t] = nil end
          if faster or (not at and lowest < low) then
            last_gain = tried
            if at and not won then solved_after = tried end
            dev.log(("%s: %s (try %d, %.0f s)"):format(id, at and (at .. " ticks") or
              ("%d eggs left, %.0f px to go"):format(math.floor(lowest / FAR), lowest % FAR), tried, os.clock() - started))
          end
          best, n, low, kept = cand, m, lowest, kept + 1
          if at then won, c = true, changes(best, n) end
          valid = math.min(valid, k)
          settle(k, m)
        end
      end
      if os.clock() - slice > 0.2 then
        A.sim_end()
        dev.step()
        slice = os.clock()
      end
    end
    local took = os.clock() - started
    dev.log(("%s: searched %.0f s: %d tries, %d kept (anchored: %d, %d kept), %d ticks played (%.0f a second)"):format(
      id, took, tried, kept, anchored_tries, anchored_kept, played, played / math.max(took, 0.001)))
    if not won then
      A.sim_end()
      dev.log(("%s: NOT SOLVED: %d eggs left, %.0f px to go"):format(id, math.floor(low / FAR), low % FAR))
      return
    end

    -- the result, played once more from the first tick with everything recorded
    local at, poses = A.bake(best, n)
    if at ~= n then dev.log(("%s: THE RESULT DOES NOT REPLAY (%s, not %d)"):format(id, tostring(at), n)) return end
    local text = tape.pack(best, n)
    local f = assert(io.open(game.path("solved_" .. id .. ".txt"), "w"))
    f:write(("%s %d %s %s %s\n"):format(room.hash, n, text, route_ticks and tostring(route_ticks) or "-", teach or "-"))
    f:close()
    assert(ghost.save(game.path("solved_" .. id .. ".ghost.txt"), ghost.pack(id, room, n, poses)))
    dev.log(("%s: SOLVED %d ticks (%.2f s), %d button changes; started from %s%d; route %s; last gain at try %d%s; tape %s"):format(
      id, n, n / 60, c, first_won and "" or "an unfinished run of ", first, route_ticks and (route_ticks .. " ticks") or "none finishes",
      last_gain, solved_after and solved_after > 0 and (", first finished at try " .. solved_after) or "", text))
  end

  math.randomseed(SEED)
  dev.wait_until(function() return A.state == "hub" end)
  dev.wait(10)
  for _, job in ipairs(JOBS) do
    solve(job)
    dev.step()
  end
end
