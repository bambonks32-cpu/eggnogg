-- Best runs, kept between sessions in the mod's storage file.
--
-- One run per room: the version of the room it was made in (the room's hash,
-- lib/rooms.lua), its length in ticks, and its tape (lib/tape.lua). The main
-- entry "<room>" holds "<hash> <ticks> <pieces> <first piece>"; a tape longer
-- than one entry continues in "<room>.<ticks>.2", ".3", ... Those are written
-- before the main entry and carry the run's length in their name, so a write
-- that is cut off half way leaves the previous run intact.
--
-- What the run looked like, for its ghost, is a file of its own (lib/ghost.lua).
--
-- The hall's notes ("hall.<what>": which medals it has shown the player, which
-- sets it has opened, and which ghost the player has chosen to race) live in
-- the same file; no room may be called "hall".

return function(tape)
  local storage = mod.storage
  local S = {}

  local function parse(main)
    if type(main) ~= "string" then return nil end
    local hash, ticks, pieces, first = main:match("^(%S+) (%d+) (%d+) (%S*)$")
    ticks, pieces = tonumber(ticks), tonumber(pieces)
    if not ticks or not pieces or pieces < 1 then return nil end
    return hash, ticks, pieces, first
  end

  local function drop_pieces(id, ticks, pieces)
    for i = 2, pieces do storage.delete(("%s.%d.%d"):format(id, ticks, i)) end
  end

  function S.forget(id)
    local _, ticks, pieces = parse(storage.get(id))
    if ticks then drop_pieces(id, ticks, pieces) end
    storage.delete(id)
  end

  -- The saved run of a room: ticks, tape text. Nil when there is none; a run
  -- made in another version of the room is forgotten.
  function S.load(id, hash)
    local was, ticks, pieces, first = parse(storage.get(id))
    if not was then return nil end
    if was ~= hash then S.forget(id) return nil end
    local parts = { first }
    for i = 2, pieces do
      local part = storage.get(("%s.%d.%d"):format(id, ticks, i))
      if type(part) ~= "string" then return nil end
      parts[i] = part
    end
    return ticks, table.concat(parts)
  end

  -- The saved run's time alone (the hall shows what was won behind every door).
  function S.ticks(id, hash)
    local was, ticks = parse(storage.get(id))
    if was == hash then return ticks end
  end

  -- The hall's notes: small numbers under a name.
  function S.note(name) return storage.get("hall." .. name) end
  function S.set_note(name, value) return storage.set("hall." .. name, value) end

  function S.save(id, hash, ticks, text)
    local _, old_ticks, old_pieces = parse(storage.get(id))
    local parts = tape.split(text)
    for i = 2, #parts do
      local ok, err = storage.set(("%s.%d.%d"):format(id, ticks, i), parts[i])
      if not ok then return false, err end
    end
    local ok, err = storage.set(id, ("%s %d %d %s"):format(hash, ticks, #parts, parts[1] or ""))
    if not ok then return false, err end
    if old_ticks and old_ticks ~= ticks then drop_pieces(id, old_ticks, old_pieces) end
    return true
  end

  return S
end
