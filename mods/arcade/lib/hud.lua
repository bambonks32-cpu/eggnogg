-- What is written on the screen: the clock, the medals to beat, the card shown
-- before a run (and the buttons its teacher holds) and the result after it. Laid out in game pixels (draw.gtext),
-- so every letter sits on the same pixel grid as the game.

return function(draw, art)
  local H = {}

  -- Medals, worst to best. Tier 0 is "none".
  local NAMES = { "BRONZE", "SILVER", "GOLD", "PLATINUM", "DEVELOPER" }
  local KEYS = { "bronze", "silver", "gold", "platinum", "developer" }
  H.NAMES = NAMES
  local DOWN, RIGHT, CHECK = 0x91, 0x92, 0x99   -- pictures in the game's font sheet

  function H.sword_cell(tier) return tier > 0 and art["sword_" .. KEYS[tier]] or art.sword_none end

  -- Ticks -> "12.34" (seconds and hundredths).
  function H.time(ticks)
    local hundredths = math.floor(ticks * 100 / 60)
    return ("%d.%02d"):format(math.floor(hundredths / 100), hundredths % 100)
  end

  -- The best medal a run can still earn at `tick`, and its time limit.
  local function reachable(medals, tick)
    for i = 1, 5 do
      if tick <= medals[i] then return 6 - i, medals[i] end
    end
    return 0, nil
  end
  H.reachable = reachable

  -- The card of a room, drawn over everything else (H.card). First all of
  -- it: a bar above with the room's name and what to do, as pictures (the eggs,
  -- then the cup), and a panel below with the five medals and their times.
  -- When the teacher sets off (lib/arcade.lua) both draw back to two thin
  -- strips, as in a film, so nothing of the room is hidden: above, the room's
  -- tip; below, how to begin.
  local TOP, PANEL, PANEL_BEST = 38, 25, 35     -- the bar above; the panel below, and with a best time in it
  local STRIP_TOP, STRIP_BOTTOM = 11, 10
  -- While all of the card is up, the view keeps the player's feet between these
  -- two heights of the picture (lib/arcade.lua), so they stand between the bars.
  H.BAND_HIGH, H.BAND_LOW = TOP + 22, 160 - STRIP_BOTTOM - PANEL_BEST - 14
  -- ... and on the result the feet are no higher than this: the result is written above the player's head.
  H.RESULT_FEET = 136
  -- Writing that lies over the room itself has a shade behind it, which thins out towards
  -- the room, so that it reads over any wall: the result's comes down over the upper part
  -- of the picture, a hint's stands at its foot.
  local SHADE, SHADE_WHOLE, SHADE_THINS = 0.74, 104, 16     -- how dark; how far down the result's is whole; and thinner over this many pixels more
  -- A hint comes only to a player who waits (after so many ticks, over so many), and its
  -- shade is low, so that a player standing on the bottom row of the picture is clear of it.
  local HINT_WAITS, HINT_FADES, HINT_WHOLE, HINT_THINS = 30, 8, 11, 6
  local INK, LINE = { 0.02, 0.015, 0.05 }, { 0.36, 0.34, 0.4 }
  local LANDS = { -8, -6, -3, 0, 1, 0 }         -- a letter or a sword dropping into its place, tick by tick
  local PICTURES = { up = "\144", down = "\145", right = "\146", left = "\147", attack = "\148", jump = "\149" }
  -- What can be pressed, with the buttons as those pictures: after a run, and before one.
  local PROMPT_NEXT = ("%s AGAIN  %s NEXT  %s HALL"):format(PICTURES.jump, PICTURES.attack, PICTURES.down)
  local PROMPT_LAST = ("%s AGAIN  %s HALL"):format(PICTURES.jump, PICTURES.attack)
  local MENU_HINT = "MENU: AGAIN   HOLD: HALL"
  local GHOSTS = {}                             -- the ghost to race (A.ghost): left and right change it
  for i, name in ipairs({ "YOUR GHOST", "DEVELOPER GHOST", "NO GHOST" }) do
    GHOSTS[i] = ("%s %s %s"):format(PICTURES.left, name, PICTURES.right)
  end

  local function bar(y, h, gw) if h > 0 then draw.gbox(0, y, gw, h, INK[1], INK[2], INK[3], 1) end end
  local function line(y, gw) draw.gbox(0, y, gw, 1, LINE[1], LINE[2], LINE[3], 1) end
  local function landing(t)               -- (nil: not there yet)
    if t >= 0 then return LANDS[t + 1] or 0 end
  end

  -- A room's tip with the buttons as pictures: "{down} + {jump} AT THE WALL".
  local captions = {}
  local function caption(room)
    if captions[room] == nil then captions[room] = room.tip and room.tip:gsub("{(%a+)}", PICTURES) or false end
    return captions[room]
  end

  -- `k`: how far the strips are in (0..1). Returns the top edge of the lower one.
  local function strips(A, gw, gh, room, k)
    local top = math.floor(STRIP_TOP * k + 0.5) - STRIP_TOP
    local bottom = gh - math.floor(STRIP_BOTTOM * k + 0.5)
    bar(top, STRIP_TOP - 1, gw)
    line(top + STRIP_TOP - 1, gw)
    draw.gtext(caption(room) or room.name or A.room_id, gw / 2, top + 2, 1, 0.92, 0.92, 0.95, 1, 0.5, false)
    line(bottom, gw)
    bar(bottom + 1, STRIP_BOTTOM - 1, gw)
    if math.floor(A.clock / 28) % 2 == 0 then draw.gtext("PRESS ANY BUTTON", gw / 2, bottom + 2, 1, 1, 1, 1, 1, 0.5, false) end
    return bottom
  end

  -- `k`: how far the card is in (0..1); `age`: ticks since it first came up
  -- (its letters and medals drop in one after another); `base`: where the
  -- panel stands (the lower strip's top edge).
  local function card(A, gw, room, medals, k, age, base)
    local mid = gw / 2
    local top = math.floor(TOP * k + 0.5) - TOP
    bar(top, TOP - 1, gw)
    line(top + TOP - 1, gw)
    local name = room.name or A.room_id
    local x = mid - draw.gtext_width(name, 2) / 2
    for i = 1, #name do
      local dy = landing(age - 1 - i)
      if dy then draw.gtext(name:sub(i, i), x + (i - 1) * 16, top + 5 + dy, 2, 1, 1, 1, 1, 0, false) end
    end

    local things = A.things
    local eggs = math.min(things.total, 16)
    local has_cup = things.goal ~= nil
    local width = eggs * 10 + (has_cup and (eggs > 0 and 30 or 12) or 0)
    local y = top + 29
    x = mid - width / 2 + 5
    for _ = 1, eggs do
      draw.gsprite("arcade", art.egg, x, y)
      x = x + 10
    end
    if has_cup then
      if eggs > 0 then
        draw.gsprite("glyphs", RIGHT, x + 4, y, { r = 0.75, g = 0.75, b = 0.75 })
        x = x + 18
      end
      draw.gsprite("arcade", art.cup_full, x, y - 1)
    end

    -- the five medals and their times; the ones already won are lit
    local best = A.best[A.room_id]
    local height = best and PANEL_BEST or PANEL
    local panel = base - math.floor(height * k + 0.5)
    if panel >= base then return end
    line(panel, gw)
    bar(panel + 1, base - panel, gw)                -- (down to and over the strip's own edge)
    if medals then
      local won = best and A.medal_for(room, best.ticks) or 0
      local step = 46
      local left = mid - step * 2
      for tier = 1, 5 do
        local dy = landing(age - 10 - tier * 3)
        if dy then
          local lit = tier <= won
          local grey, dim = lit and 1 or 0.55, lit and 1 or 0.8
          local gx = left + (tier - 1) * step
          draw.gsprite("arcade", H.sword_cell(tier), gx, panel + 8 + dy, { r = dim, g = dim, b = dim })
          draw.gtext(H.time(medals[6 - tier]), gx, panel + 13, 1, grey, grey, grey, 1, 0.5, false)
          if lit and (A.clock + tier * 17) % 90 < 8 then draw.gsprite("misc", 36, gx + 5, panel + 6) end
        end
      end
    end
    if best and age > 28 then draw.gtext("BEST " .. H.time(best.ticks), mid, panel + 25, 1, 1, 1, 1, 1, 0.5, false) end
  end

  -- The buttons the teacher holds, over its head: a cross for the directions
  -- and the game's own pictures for jump and attack (attack only in rooms
  -- whose teacher uses it). What is held is lit, what has just been pressed
  -- jumps a pixel outward, and what was let go glows on for a moment: a jump is
  -- often held for two ticks only. No box behind them, only a dark edge: an egg
  -- over the teacher's head stays in sight.
  -- Where the teacher pressed jump or attack, the buttons of that moment stay
  -- hanging in the air, paler: by the end of its run the way through the room
  -- can be read off them.
  local ARMS = { { 3, 0, 0x20, 0, -1 }, { 0, 3, 0x08, -1, 0 }, { 6, 3, 0x04, 1, 0 }, { 3, 6, 0x10, 0, 1 } }    -- x, y of each arm; its button; which way is outward
  local JUMP_PICTURE, ATTACK_PICTURE = 0x95, 0x94
  local AROUND = { { -1, 0 }, { 1, 0 }, { 0, -1 }, { 0, 1 }, { -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 } }
  local DARK = { r = INK[1], g = INK[2], b = INK[3], a = 0.9 }
  local UNLIT, MARKED = 0.44, 0.8         -- how bright: a button not held; a held one on a mark
  local HOPS, GLOWS = 4, 14               -- ticks a pressed button stays out; ticks a released one glows on
  local PAD_UP = 29                       -- the buttons' top edge over the player's feet
  local tone = { r = 1, g = 1, b = 1 }
  local bit = require("bit")

  -- How lit one of the teacher's buttons is on this tick (0..1), and whether it is out.
  local function lit(d, clock, button)
    if bit.band(d.mask, button) ~= 0 then return 1, clock - (d.at[button] or -HOPS) < HOPS end
    return math.max(0, 1 - (clock - (d.off[button] or -GLOWS)) / GLOWS), false
  end

  local function picture(index, x, y, level)
    for e = 1, 8 do draw.sprite("glyphs", index, x + AROUND[e][1], y + AROUND[e][2], DARK) end
    tone.r = level
    tone.g, tone.b = level, level + (1 - level) * 0.1
    draw.sprite("glyphs", index, x, y, tone)
  end

  -- One set of buttons, its top-left corner at a world position: the
  -- teacher's own (`d`, `clock`), or a mark it left behind (`mark`: the
  -- buttons held there; paler, and only the pictures that were pressed).
  local function buttons(x0, y0, attacks, d, clock, mark)
    draw.rect(x0 + 2, y0 - 1, 5, 11, INK[1], INK[2], INK[3], 0.9)
    draw.rect(x0 - 1, y0 + 2, 3, 5, INK[1], INK[2], INK[3], 0.9)
    draw.rect(x0 + 7, y0 + 2, 3, 5, INK[1], INK[2], INK[3], 0.9)
    local low, high = mark and UNLIT * 0.75 or UNLIT, mark and MARKED or 1
    draw.rect(x0 + 3, y0 + 3, 3, 3, low * 0.7, low * 0.68, low * 0.8, 1)
    for i = 1, 6 do
      local arm = ARMS[i]
      local button = arm and arm[3] or (i == 5 and 0x02 or 0x01)
      local shine, out = 0, false
      if mark then shine = bit.band(mark, button) ~= 0 and 1 or 0
      else shine, out = lit(d, clock, button) end
      local level, step = low + (high - low) * shine, out and 1 or 0
      if arm then
        draw.rect(x0 + arm[1] + arm[4] * step, y0 + arm[2] + arm[5] * step, 3, 3, level, level, level + (1 - level) * 0.1, 1)
      elseif (i == 5 or attacks) and (shine > 0 or not mark) then
        picture(i == 5 and JUMP_PICTURE or ATTACK_PICTURE, x0 + (i == 5 and 16 or 26), y0 + 5 - step, level)
      end
    end
  end

  local function pad(A, d, p)
    local v = A.view
    local w = d.attacks and 30 or 20
    for i = 1, #d.marks do
      local m = d.marks[i]
      buttons(m.x - w / 2, m.y - PAD_UP, d.attacks, nil, nil, m.mask)
    end
    -- over the head, and never out of the picture or under the upper strip
    local left, top = v.x - v.vw / 2 + 3, v.y - v.vh / 2 + STRIP_TOP + 3
    buttons(math.max(left, math.min(left + v.vw - 6 - w, p.x - w / 2)), math.max(top, p.y - PAD_UP), d.attacks, d, A.clock)
  end

  -- The ghost that is raced: a new choice drops into its place.
  local function ghost_line(A, mid, y)
    local t = A.clock - A.ghost_at
    local grey = t < 20 and 1 or 0.75
    draw.gtext(GHOSTS[A.ghost], mid, y + math.floor(landing(t) / 2), 1, grey, grey, grey, 1, 0.5)
  end

  -- `from`: the edge of the picture a shade hangs from (0: the top) or stands on (the picture's height);
  -- `whole`: how many pixels of it are fully dark; `k`: how far it is in (0..1); `thins`: over
  -- how many pixels more it thins out.
  local function shade(gw, from, whole, k, thins)
    thins = thins or SHADE_THINS
    local a, down = SHADE * k, from == 0 and 1 or -1
    draw.gbox(0, from == 0 and 0 or from - whole, gw, whole, INK[1], INK[2], INK[3], a)
    for i = 1, thins / 2 do
      local y = from + down * (whole + i * 2) - (down > 0 and 2 or 0)
      draw.gbox(0, y, gw, 2, INK[1], INK[2], INK[3], a * (1 - i / (thins / 2 + 1)))
    end
  end

  local function result(A, gw, gh, room, medals)
    local r, since, mid = A.result, A.since, gw / 2
    if A.watch then
      -- the chosen ghost runs the room once more: its clock and whose it is, as in a run, and nothing else in the way
      local w = A.watch
      draw.gtext(H.time(math.min(w.t, w.len)), mid, 5, 2, 1, 1, 1, 1, 0.5)
      ghost_line(A, mid, 25)
      return
    end
    if since < 5 then return end
    shade(gw, 0, SHADE_WHOLE, math.min(1, (since - 4) / 12))
    if since < 6 then return end
    local size = since < 9 and 4 or 3
    draw.gtext(H.time(r.ticks), mid, 12 - (size - 3) * 4, size, 1, 1, 1, 1, 0.5)
    if since < A.PRIZE_LANDS + 4 then return end
    if r.medal > 0 then
      -- the name in white, the colour is the sword's: one at each end
      local half = draw.gtext_width(NAMES[r.medal], 2) / 2
      draw.gtext(NAMES[r.medal], mid, 40, 2, 1, 1, 1, 1, 0.5)
      draw.gsprite("arcade", H.sword_cell(r.medal), mid - half - 11, 48, { flip = true })
      draw.gsprite("arcade", H.sword_cell(r.medal), mid + half + 11, 48)
    else
      draw.gtext("NO MEDAL", mid, 40, 2, 0.6, 0.6, 0.65, 1, 0.5)
    end
    if since < A.PRIZE_LANDS + 12 then return end
    if r.record and r.before then
      draw.gtext("NEW BEST  -" .. H.time(r.before - r.ticks), mid, 60, 1, 1, 1, 1, 1, 0.5)
    elseif r.record then
      draw.gtext("FIRST CLEAR", mid, 60, 1, 1, 1, 1, 1, 0.5)
    elseif r.before then
      draw.gtext(("BEST %s  +%s"):format(H.time(r.before), H.time(r.ticks - r.before)), mid, 60, 1, 0.75, 0.75, 0.78, 1, 0.5)
    end
    if medals and r.medal < 5 then
      local text = H.time(medals[5 - r.medal])
      local w = draw.gtext_width(text, 1) + 18
      draw.gsprite("arcade", H.sword_cell(r.medal + 1), mid - w / 2 + 8, 76)
      draw.gtext(text, mid - w / 2 + 18, 72, 1, 0.75, 0.75, 0.78, 1)
    end
    if since <= A.PROMPTS then return end
    if math.floor(A.clock / 28) % 2 == 0 then
      draw.gtext(room.next and PROMPT_NEXT or PROMPT_LAST, mid, 88, 1, 1, 1, 1, 1, 0.5)
    end
    if A.can_ghost then ghost_line(A, mid, 100) end
  end

  function H.draw(A)
    local state, room = A.state, A.room
    if not room or state == "hub" or state == "settle" or state == "leaving" then return end
    local gw, gh = draw.gui_size()
    local mid = gw / 2
    local medals = A.medals(room)
    local things = A.things

    if state == "won" and A.result then
      result(A, gw, gh, room, medals)
      return
    end
    if state == "card" then
      local d, p = A.demo, A.player
      if d and p and (d.phase ~= "wait" or not A.card.wanted) then pad(A, d, p) end
      return
    end

    -- the clock, and under it the best medal still within reach
    draw.gtext(H.time(A.tick), mid, 5, 2, 1, 1, 1, 1, 0.5)
    if medals then
      local tier, limit = reachable(medals, A.tick + 1)     -- the next tick is the earliest finish
      if tier > 0 then
        local text = H.time(limit)
        local w = draw.gtext_width(text, 1) + 18
        draw.gsprite("arcade", H.sword_cell(tier), mid - w / 2 + 8, 29)
        draw.gtext(text, mid - w / 2 + 18, 25, 1, 0.8, 0.8, 0.84, 1)
      end
    end

    -- eggs still to pop
    if things.total > 0 then
      draw.gsprite("arcade", art.egg, 9, 9)
      draw.gtext(tostring(things.left), 16, 6, 1, 1, 1, 1, 1)
    end

    -- the best time so far
    local best = A.best[A.room_id]
    if best then
      local text = H.time(best.ticks)
      draw.gtext(text, gw - 5, 6, 1, 0.8, 0.8, 0.84, 1, 1)
      local tier = A.medal_for(room, best.ticks)
      if tier > 0 then draw.gsprite("arcade", H.sword_cell(tier), gw - 14 - draw.gtext_width(text, 1), 10) end
    end

    -- waiting for the first press: an arrow bobs over the player, and to one who
    -- goes on waiting the one button that is not for playing is explained
    if state == "ready" then
      local p = A.player
      if p then
        local bob = math.floor(math.sin(A.clock / 9) * 1.5 + 0.5)
        draw.sprite("glyphs", DOWN, p.x, p.y - 22 + bob)
      end
      local k = math.min(1, (A.since - HINT_WAITS) / HINT_FADES)
      if k > 0 and A.card.thin <= 0 and A.card.whole <= 0 then
        shade(gw, gh, HINT_WHOLE, 0.8 * k, HINT_THINS)
        draw.gtext(MENU_HINT, mid, gh - 10, 1, 0.6, 0.6, 0.65, k, 0.5)
      end
    end
  end

  -- The room's card, over everything else on the screen (the cover between
  -- rooms too). How far it is in is the flow's to say: A.card (lib/arcade.lua).
  function H.card(A)
    local c, room = A.card, A.room
    if not room or (c.thin <= 0 and c.whole <= 0) then return end
    local gw, gh = draw.gui_size()
    local base = strips(A, gw, gh, room, math.max(c.thin, c.whole))
    if c.whole > 0 then card(A, gw, room, A.medals(room), c.whole, c.age, base) end
  end

  return H
end
