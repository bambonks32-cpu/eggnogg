-- Small text panel anchored to a screen corner.
-- Loaded with mod.dofile, so it shares the mod's environment (`mod`, `config`, ...).

local hud = {}

local MARGIN = 12
local PADDING = 6
local LINE_GAP = 4

-- lines: array of strings.
-- opts.corner: top_left | top_right | bottom_left | bottom_right
-- opts.scale: requested text scale
function hud.draw(lines, opts)
  opts = opts or {}
  local scale = mod.ui.readable_scale(opts.scale or 1.0)

  local width, line_height = 0, 0
  for i = 1, #lines do
    local w, h = mod.ui.measure_text(lines[i], scale)
    if w > width then width = w end
    if h > line_height then line_height = h end
  end

  local panel_w = width + PADDING * 2
  local panel_h = #lines * line_height + (#lines - 1) * LINE_GAP + PADDING * 2

  local screen_w, screen_h = mod.ui.screen_size()
  local corner = opts.corner or "top_left"
  local x, y = MARGIN, MARGIN
  if corner == "top_right" or corner == "bottom_right" then
    x = screen_w - panel_w - MARGIN
  end
  if corner == "bottom_left" or corner == "bottom_right" then
    y = screen_h - panel_h - MARGIN
  end

  mod.ui.begin_overlay()
  mod.ui.rect(x, y, panel_w, panel_h, 0, 0, 0, 0.6)
  for i = 1, #lines do
    local line_y = y + PADDING + (i - 1) * (line_height + LINE_GAP)
    if i == 1 then
      mod.ui.text_at(lines[i], x + PADDING, line_y, scale, 1, 0.9, 0.4, 1)
    else
      mod.ui.text_at(lines[i], x + PADDING, line_y, scale, 1, 1, 1, 1)
    end
  end
  mod.ui.end_overlay()
end

return hud
