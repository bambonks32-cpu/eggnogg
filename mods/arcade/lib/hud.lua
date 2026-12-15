-- What is written on the screen: the clock, the medals to beat, the prompts
-- and the result of a run.

return function(draw)
  local H = {}

  local MEDAL_NAMES = { "BRONZE", "SILVER", "GOLD", "PLATINUM", "DEVELOPER" }
  local MEDAL_COLOURS = {
    { 0.80, 0.50, 0.25 }, { 0.80, 0.84, 0.90 }, { 1.00, 0.82, 0.25 }, { 0.55, 0.95, 1.00 }, { 1.00, 0.35, 0.60 },
  }
  H.MEDAL_NAMES, H.MEDAL_COLOURS = MEDAL_NAMES, MEDAL_COLOURS

  -- Ticks -> "12.34" (seconds and hundredths).
  function H.time(ticks)
    local hundredths = math.floor(ticks * 100 / 60)
    return ("%d.%02d"):format(math.floor(hundredths / 100), hundredths % 100)
  end

  function H.draw(A)
    local w, h = draw.screen()
    local state, room = A.state, A.room
    if state == "hub" or state == "settle" or not room then return end
    local medals = A.medals(room)

    -- the clock
    draw.label(H.time(A.tick), w / 2, 18, 5, 1, 1, 1, 1, 0.5)

    -- the next medal to beat (or the best one already missed)
    if medals and state ~= "won" then
      local next_tier, limit
      for i = 1, 5 do
        if A.tick <= medals[i] then next_tier, limit = 6 - i, medals[i] break end
      end
      if next_tier then
        local c = MEDAL_COLOURS[next_tier]
        draw.label(MEDAL_NAMES[next_tier] .. " " .. H.time(limit), w / 2, 64, 2, c[1], c[2], c[3], 1, 0.5)
      end
    end

    if state == "ready" then
      local name = room.name or A.room_id
      draw.label(name, w / 2, h / 2 - 96, 4, 1, 1, 1, 1, 0.5)
      if math.floor(A.clock / 30) % 2 == 0 then draw.label("PRESS ANY BUTTON", w / 2, h / 2 - 48, 2, 1, 1, 1, 0.9, 0.5) end
      local best = A.best[A.room_id]
      if best then draw.label("BEST " .. H.time(best.ticks), w / 2, h - 44, 2, 1, 1, 1, 0.9, 0.5) end
    elseif state == "won" and A.result then
      local r = A.result
      draw.box(0, h / 2 - 84, w, 150, 0.03, 0.02, 0.06, 0.78)
      draw.label(H.time(r.ticks), w / 2, h / 2 - 70, 8, 1, 1, 1, 1, 0.5)
      if r.medal > 0 then
        local c = MEDAL_COLOURS[r.medal]
        draw.label(MEDAL_NAMES[r.medal], w / 2, h / 2 + 4, 4, c[1], c[2], c[3], 1, 0.5)
      end
      if r.record and r.before then
        draw.label(("NEW BEST  -%s"):format(H.time(r.before - r.ticks)), w / 2, h / 2 + 42, 2, 1, 1, 1, 1, 0.5)
      elseif r.record then
        draw.label("FIRST CLEAR", w / 2, h / 2 + 42, 2, 1, 1, 1, 1, 0.5)
      elseif r.before then
        draw.label(("BEST %s  +%s"):format(H.time(r.before), H.time(r.ticks - r.before)), w / 2, h / 2 + 42, 2, 0.8, 0.8, 0.8, 1, 0.5)
      end
    end
  end

  return H
end
