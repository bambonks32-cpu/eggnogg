-- Drawing helpers: world positions to the screen, the game's sprites, text.
-- Everything is drawn on top of the game from mod.on_frame.

local draw = {}

local ui = mod.ui
local sw, sh = 960, 640
local view = { x = 0, y = 0, zoom = 1 }    -- centre of the screen in world pixels
local scale = 4                            -- screen pixels per world pixel

-- The game draws the world a little lower than its camera position says
-- (measured against a standing player's sprite).
local NATIVE_SHIFT_Y = 5.5

local base = {}                            -- sheet name -> first global sprite id
local SHEETS = { "misc", "sprites", "tiles", "arcade" }
local OPTS = { scale_x = 1, scale_y = 1, angle = 0, flip = false, r = 1, g = 1, b = 1, a = 1 }

-- Call once per frame. `cam` is the mod's own camera { x, y, zoom } when it
-- frames the room itself, nil while the game's camera is in charge.
function draw.begin(cam)
  sw, sh = ui.screen_size()
  if cam then
    view.x, view.y, view.zoom = cam.x, cam.y - (cam.shift or 0), cam.zoom
  else
    local native = mod.game.camera()
    if not native or not native.w or native.w <= 0 then return false end
    view.x, view.y, view.zoom = native.x, native.y - NATIVE_SHIFT_Y, 240 / native.w
  end
  scale = sw / 240 * view.zoom
  for i = 1, #SHEETS do
    local id = ui.sheet_base(SHEETS[i])
    base[SHEETS[i]] = (id and id >= 0) and id or false
  end
  return true
end

function draw.screen() return sw, sh end
function draw.scale() return scale end

-- World -> screen, rounded to whole screen pixels.
function draw.w2s(x, y)
  return math.floor((x - view.x) * scale + sw / 2 + 0.5), math.floor((y - view.y) * scale + sh / 2 + 0.5)
end

-- A filled rectangle in world pixels (top-left corner, size).
function draw.rect(x, y, w, h, r, g, b, a)
  local sx, sy = draw.w2s(x, y)
  ui.rect(sx, sy, w * scale, h * scale, r, g, b, a or 1)
end

-- One world pixel (or a size x size block) with its top-left corner on the pixel grid.
function draw.pixel(x, y, size, r, g, b, a)
  local sx, sy = draw.w2s(math.floor(x), math.floor(y))
  ui.rect(sx, sy, size * scale, size * scale, r, g, b, a or 1)
end

-- A cell of a sprite sheet centred on a world position.
function draw.sprite(sheet, index, x, y, o)
  local first = base[sheet]
  if not first then return end
  local sx, sy = draw.w2s(x, y)
  local k = scale / 4
  OPTS.scale_x, OPTS.scale_y = (o and o.sx or 1) * k, (o and o.sy or 1) * k
  OPTS.angle, OPTS.flip = o and o.angle or 0, o and o.flip or false
  OPTS.r, OPTS.g, OPTS.b, OPTS.a = o and o.r or 1, o and o.g or 1, o and o.b or 1, o and o.a or 1
  ui.draw_sprite(first + index, sx, sy, OPTS)
end

-- Screen-space pieces (HUD): positions in screen pixels.
function draw.box(x, y, w, h, r, g, b, a) ui.rect(x, y, w, h, r, g, b, a or 1) end

-- Text in the game's 8x8 font. `size` is in screen pixels per font pixel.
-- align: 0 left (default), 0.5 centred, 1 right.
local TEXT = { scale = 1, color = { 1, 1, 1 }, alpha = 1 }
function draw.text(text, x, y, size, r, g, b, a, align)
  size = size or 2
  if align and align ~= 0 then x = x - #text * 8 * size * align end
  ui.text_at(text, math.floor(x + 0.5), math.floor(y + 0.5), size, r or 1, g or 1, b or 1, a or 1)
end

-- Text with a one-pixel dark outline, readable over anything.
function draw.label(text, x, y, size, r, g, b, a, align)
  size = size or 2
  if align and align ~= 0 then x = x - #text * 8 * size * align end
  x, y = math.floor(x + 0.5), math.floor(y + 0.5)
  local oa = (a or 1) * 0.85
  for dx = -1, 1 do
    for dy = -1, 1 do
      if dx ~= 0 or dy ~= 0 then ui.text_at(text, x + dx * size, y + dy * size, size, 0.05, 0.04, 0.08, oa) end
    end
  end
  ui.text_at(text, x, y, size, r or 1, g or 1, b or 1, a or 1)
end

return draw
