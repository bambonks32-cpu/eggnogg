-- What is written on the screen: the clock, the medals to beat, the card shown
-- before a run and the result after it. Laid out in game pixels (draw.gtext),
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

  -- The card shown when a room is entered: its name, what to do (as pictures:
  -- the eggs, then the cup), the five medals and their times.
  local function card(A, gw, gh, room, medals)
    local mid = gw / 2
    draw.gbox(0, 0, gw, gh, 0.02, 0.015, 0.05, 0.86)
    draw.gtext(room.name or A.room_id, mid, 22, 2, 1, 1, 1, 1, 0.5)

    local things = A.things
    local eggs = math.min(things.total, 8)
    local has_cup = things.goal ~= nil
    local width = eggs * 10 + (has_cup and (eggs > 0 and 30 or 12) or 0)
    local x = mid - width / 2 + 5
    for _ = 1, eggs do
      draw.gsprite("arcade", art.egg, x, 54)
      x = x + 10
    end
    if has_cup then
      if eggs > 0 then
        draw.gsprite("glyphs", RIGHT, x + 4, 54, { r = 0.75, g = 0.75, b = 0.75 })
        x = x + 18
      end
      draw.gsprite("arcade", art.cup_full, x, 53)
    end

    -- the five medals and their times; the ones already won are lit
    local best = A.best[A.room_id]
    if medals then
      local won = best and A.medal_for(room, best.ticks) or 0
      local step = 44
      local left = mid - step * 2
      for tier = 1, 5 do
        local lit = tier <= won
        local grey = lit and 1 or 0.62
        local gx = left + (tier - 1) * step
        draw.gsprite("arcade", H.sword_cell(tier), gx, 80)
        draw.gtext(H.time(medals[6 - tier]), gx, 90, 1, grey, grey, grey, 1, 0.5)
        if lit then
          draw.gsprite("glyphs", CHECK, gx, 104)
          if (A.clock + tier * 17) % 90 < 8 then draw.gsprite("misc", 36, gx + 5, 78) end
        end
      end
    end
    if best then draw.gtext("BEST " .. H.time(best.ticks), mid, 118, 1, 1, 1, 1, 1, 0.5) end
    if math.floor(A.clock / 28) % 2 == 0 then draw.gtext("PRESS ANY BUTTON", mid, 138, 1, 1, 1, 1, 1, 0.5) end
  end

  local function result(A, gw, gh, room, medals)
    local r, since, mid = A.result, A.since, gw / 2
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
    if since > A.PRIZE_LANDS + 20 and math.floor(A.clock / 28) % 2 == 0 then
      draw.gtext("JUMP AGAIN  ATTACK NEXT", mid, 88, 1, 1, 1, 1, 1, 0.5)
    end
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
      card(A, gw, gh, room, medals)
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

    -- waiting for the first press: an arrow bobs over the player
    if state == "ready" then
      local p = A.player
      if p then
        local bob = math.floor(math.sin(A.clock / 9) * 1.5 + 0.5)
        draw.sprite("glyphs", DOWN, p.x, p.y - 22 + bob)
      end
    end
  end

  return H
end
