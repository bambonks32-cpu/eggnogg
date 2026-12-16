-- A reactive runner for terrain exploration, and the P1 "park" helper.
local B = {}

-- Keep P1 out of the way: dead, parked high above P0, its respawn timer held.
function B.park(lab)
  local p = lab.ptr(1)
  lab.poke(1, 0x78, "u8", 8)
  lab.poke(1, 0x18, "i32", 100)
  lab.poke(1, 0x0D, "u8", 0)
  -- far from player 0 (at player 0's x it can still put player 0 into the fencing stance, m20)
  local x0 = 20
  lab.poke(1, 0x24, "f32", x0); lab.poke(1, 0x2C, "f32", x0)
  lab.poke(1, 0x28, "f32", -100); lab.poke(1, 0x30, "f32", -100)
  lab.poke(1, 0x34, "f32", 0); lab.poke(1, 0x38, "f32", 0)
  lab.poke(1, 0x12, "u8", 1)
end

-- deadly tile (water, spikes surface) or no floor
local function tile_kind(lab, C, x, y)
  local id = C.tile(lab, x, y)
  if not id then return "out" end
  if id == 5 then return "spike" end
  if id == 6 then return "mine" end
  local solid, deadly = C.tinfo(lab, id)
  if deadly ~= 0 then return "water" end
  if solid ~= 0 then return "solid" end
  return "air"
end
B.tile_kind = tile_kind

-- returns a policy: hold right, jump when a wall is close ahead or the floor ends.
function B.reactive(opts)
  opts = opts or {}
  local look = opts.look or 10
  local last_jump = -100
  return function(t, lab, st)
    local C = lab.include("common")
    local p = lab.p(0)
    local b = "right"
    if p.grounded and t - last_jump > 4 then
      local fy = p.y + 1
      local ahead_wall = tile_kind(lab, C, p.x + look, p.y - 4) == "solid" or tile_kind(lab, C, p.x + look, p.y - 20) == "solid"
      local below = tile_kind(lab, C, p.x + look, fy + 2)
      local gap = below ~= "solid" and below ~= "mine"
      if ahead_wall or gap then
        last_jump = t
        b = "right+jump"
      end
    end
    if not p.grounded and p.vy > -0.5 and lab.bit.band(p.col, 4) ~= 0 then b = "right+jump" end  -- wall jump attempt
    return b
  end
end

return B
