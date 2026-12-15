-- Drawing helpers: world positions to the screen, the game's sprites, text.
-- Everything is drawn on top of the game from mod.on_frame.
--
-- The game queues sprites and draws them together, while mod.ui.rect draws at
-- once, so a rectangle would always end up under every sprite of the frame.
-- Everything here is therefore a sprite: rectangles are made of one white cell
-- of the mod's own sheet, enlarged and tinted. What is drawn later is on top.
--
-- A sprite can only be enlarged by the same factor both ways: Yule 2.1.2 hands
-- scale_x and scale_y to the game's turtle_set_scale, which takes one number
-- and uses it for both (scale_y is ignored). So a rectangle is laid out of
-- squares, and nothing here squashes or stretches a sprite.

local draw = {}

local ui = mod.ui
local sw, sh = 960, 640
local view = { x = 0, y = 0, zoom = 1 }    -- centre of the screen in world pixels
local scale = 4                            -- screen pixels per world pixel
local unit = 4                             -- screen pixels per game pixel (the scale at zoom 1)

local base = {}                            -- sheet name -> first global sprite id
local SHEETS = { "misc", "sprites", "tiles", "glyphs", "arcade" }
local OPTS = { scale = 1, angle = 0, flip = false, r = 1, g = 1, b = 1, a = 1 }
local QUAD = { scale = 1, angle = 0, flip = false, r = 1, g = 1, b = 1, a = 1 }
local WHITE_CELL, CELL = 0, 16             -- the white cell of the mod's sheet (art.white) and its size

-- Call once per frame with the view the mod set: { x, y, zoom, vw } (centre in
-- world pixels, zoom, and the width of the world one screen shows at zoom 1).
-- Everything drawn until draw.finish() lands on top of the game's own picture.
function draw.begin(cam)
  sw, sh = ui.screen_size()
  view.x, view.y, view.zoom = cam.x, cam.y, cam.zoom or 1
  unit = sw / (cam.vw or 240)
  scale = unit * view.zoom
  for i = 1, #SHEETS do
    local id = ui.sheet_base(SHEETS[i])
    base[SHEETS[i]] = (id and id >= 0) and id or false
  end
  if not base.arcade then return false end   -- the mod's sheet is not in the atlas yet
  ui.begin_overlay()
  return true
end

function draw.finish() ui.end_overlay() end

function draw.white(cell) WHITE_CELL = cell end
function draw.screen() return sw, sh end
function draw.scale() return scale end

-- World -> screen, rounded to whole screen pixels.
function draw.w2s(x, y)
  return math.floor((x - view.x) * scale + sw / 2 + 0.5), math.floor((y - view.y) * scale + sh / 2 + 0.5)
end

-- World -> HUD (game pixels from the screen's top-left corner).
function draw.w2g(x, y)
  return (x - view.x) * view.zoom + sw / unit / 2, (y - view.y) * view.zoom + sh / unit / 2
end

-- A filled rectangle in screen pixels (top-left corner, size; whole pixels).
-- Laid out of squares that do not overlap, the largest first: a square is one
-- sprite, a screen-wide bar a few dozen.
local function quad(sx, sy, w, h, r, g, b, a)
  w, h = math.floor(w + 0.5), math.floor(h + 0.5)
  if w <= 0 or h <= 0 then return end
  QUAD.r, QUAD.g, QUAD.b, QUAD.a = r or 1, g or 1, b or 1, a or 1
  local cell = base.arcade + WHITE_CELL
  while w > 0 and h > 0 do
    local side = math.min(w, h)
    QUAD.scale = side / CELL
    if w >= h then
      for _ = 1, math.floor(w / side) do
        ui.draw_sprite(cell, sx + side / 2, sy + side / 2, QUAD)
        sx, w = sx + side, w - side
      end
    else
      for _ = 1, math.floor(h / side) do
        ui.draw_sprite(cell, sx + side / 2, sy + side / 2, QUAD)
        sy, h = sy + side, h - side
      end
    end
  end
end

-- A filled rectangle in world pixels (top-left corner, size).
function draw.rect(x, y, w, h, r, g, b, a)
  local sx, sy = draw.w2s(x, y)
  quad(sx, sy, w * scale, h * scale, r, g, b, a)
end

-- One world pixel (or a size x size block) with its top-left corner on the pixel grid.
function draw.pixel(x, y, size, r, g, b, a)
  local sx, sy = draw.w2s(math.floor(x), math.floor(y))
  quad(sx, sy, size * scale, size * scale, r, g, b, a)
end

-- A cell of a sprite sheet centred on a world position.
function draw.sprite(sheet, index, x, y, o)
  local first = base[sheet]
  if not first then return end
  local sx, sy = draw.w2s(x, y)
  OPTS.scale = (o and o.scale or 1) * scale       -- draw_sprite's scale is screen pixels per sprite pixel
  OPTS.angle, OPTS.flip = o and o.angle or 0, o and o.flip or false
  OPTS.r, OPTS.g, OPTS.b, OPTS.a = o and o.r or 1, o and o.g or 1, o and o.b or 1, o and o.a or 1
  ui.draw_sprite(first + index, sx, sy, OPTS)
end

-- Screen-space pieces, in screen pixels.
draw.box = quad

-- The HUD is laid out in game pixels: the screen is as many game pixels wide as
-- the world it shows (240 in the game's default window), so text and icons sit
-- on the same pixel grid as everything else. Positions below are game pixels
-- from the top-left corner; `gui_size()` says how many there are.
local ADVANCE = 8                          -- the game's font: 8 x 8 cells, spacing included

function draw.unit() return unit end
function draw.gui_size() return sw / unit, sh / unit end

function draw.gbox(x, y, w, h, r, g, b, a)
  quad(math.floor(x * unit + 0.5), math.floor(y * unit + 0.5), math.floor(w * unit + 0.5), math.floor(h * unit + 0.5), r, g, b, a)
end

function draw.gtext_width(text, size) return #text * ADVANCE * (size or 1) end

-- Text in the game's font, one glyph at a time from the game's own glyph sheet
-- (mod.ui.text_at rescales text for readability, which takes it off the pixel
-- grid). `size` is game pixels per font pixel. align: 0 left (default), 0.5
-- centred, 1 right. `outline` (default true) adds a dark edge one game pixel
-- wide so it reads over anything.
local GLYPH = { scale = 1, angle = 0, flip = false, r = 1, g = 1, b = 1, a = 1 }
local EDGE = { { -1, 0 }, { 1, 0 }, { 0, -1 }, { 0, 1 }, { -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 } }
function draw.gtext(text, x, y, size, r, g, b, a, align, outline)
  local first = base.glyphs
  if not first then return end
  size = size or 1
  if align and align ~= 0 then x = x - draw.gtext_width(text, size) * align end
  local k = size * unit
  local sx, sy = math.floor(x * unit + 0.5) + 4 * k, math.floor(y * unit + 0.5) + 4 * k
  GLYPH.scale = k
  if outline ~= false then
    GLYPH.r, GLYPH.g, GLYPH.b, GLYPH.a = 0.04, 0.03, 0.07, (a or 1) * 0.92
    for e = 1, 8 do
      local ox, oy = EDGE[e][1] * unit, EDGE[e][2] * unit
      for i = 1, #text do
        local byte = text:byte(i)
        if byte ~= 32 then ui.draw_sprite(first + byte, sx + (i - 1) * 8 * k + ox, sy + oy, GLYPH) end
      end
    end
  end
  GLYPH.r, GLYPH.g, GLYPH.b, GLYPH.a = r or 1, g or 1, b or 1, a or 1
  for i = 1, #text do
    local byte = text:byte(i)
    if byte ~= 32 then ui.draw_sprite(first + byte, sx + (i - 1) * 8 * k, sy, GLYPH) end
  end
end

-- A sheet cell centred on a HUD position.
function draw.gsprite(sheet, index, x, y, o)
  local first = base[sheet]
  if not first then return end
  OPTS.scale = (o and o.scale or 1) * unit
  OPTS.angle, OPTS.flip = o and o.angle or 0, o and o.flip or false
  OPTS.r, OPTS.g, OPTS.b, OPTS.a = o and o.r or 1, o and o.g or 1, o and o.b or 1, o and o.a or 1
  ui.draw_sprite(first + index, math.floor(x * unit + 0.5), math.floor(y * unit + 0.5), OPTS)
end

return draw
