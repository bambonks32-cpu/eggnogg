-- First look: tile table, and each hazard met once with events printed. ENV=hazards
return function(lab)
  local ffi = require("ffi")
  lab.section("tile info table")
  for id = 0, 0x1f do
    local b = 0x55AB40 + id * 0x2c
    local s = {}
    for o = 0, 0x23 do s[#s + 1] = ("%02x"):format(lab.peek(b, o, "u8")) end
    lab.note(("tile %02x: solid=%d liquid=%d bytes %s act=%08x"):format(id, lab.peek(b, 6, "u8"), lab.peek(b, 8, "u8"), table.concat(s, ""), lab.peek(b, 0x24, "u32")))
  end
  lab.section("room tiles")
  for room = 0, 2 do
    local rt = mod.game.room_tiles(room)
    if rt then
      lab.note(("room %s w=%s h=%s"):format(tostring(rt.room), tostring(rt.w), tostring(rt.h)))
      for r = 0, (rt.h or 12) - 1 do
        local s = {}
        for c = 0, (rt.w or 33) - 1 do s[#s + 1] = ("%02x"):format(rt.ids[r * rt.w + c + 1] or 0) end
        lab.note(("r%02d %s"):format(r, table.concat(s, " ")))
      end
    end
  end
  local t = mod.game.room_tile(3, 9, 1)
  lab.note("room_tile(3,9,1): " .. (t and ("exists=%s id=%s frame=%s arg=%s"):format(tostring(t.exists), tostring(t.id), tostring(t.frame), tostring(t.arg)) or "nil"))
  local S = lab.spots
  local function trial(name, setup, n, in0)
    lab.reset()
    lab.place(1, { x = 800, facing = -1 })
    setup()
    lab.run(2, nil, nil, { log = false })
    lab.section(name)
    lab.run(n, in0, nil, { log = false, events = true, things = true })
    local p = lab.p(0)
    lab.note(("%s: end x=%.1f y=%.2f st=%d dead=%s"):format(name, p.x, p.y, p.state, tostring(p.dead)))
  end
  trial("walk onto mine", function() lab.place(0, { x = S.mine.left.x, facing = 1 }) end, 100, { { 1, 12, "right" } })
  trial("stand on mine", function() lab.place(0, { x = S.mine.on.x, facing = 1 }) end, 80, nil)
  trial("walk over spikes", function() lab.place(0, { x = S.spikes.left.x, facing = 1 }) end, 60, "right")
  trial("jump onto spikes", function() lab.place(0, { x = S.spikes.left.x, facing = 1 }) end, 60, { { 1, 60, "right" }, { 1, 1, "jump" } })
  trial("jump under hanging", function() lab.place(0, { x = S.hanging_spikes.below.x + 8, facing = 1 }) end, 60, { { 1, 1, "jump" } })
  trial("walk into water", function() lab.place(0, { x = S.water.left.x, facing = 1 }) end, 60, "right")
  trial("walk into spike ball", function() lab.place(0, { x = S.spike_ball.left.x, facing = 1 }) end, 60, "right")
end
