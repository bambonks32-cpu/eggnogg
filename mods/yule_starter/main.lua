-- Yule Starter: entry script.
--
-- This mod is deliberately cosmetic-only: it registers no tick handler and makes
-- no mutating mod.game call, so Yule keeps it running during online matches.
-- Put gameplay logic (mod.on_tick, mod.game.set_input, ...) in a separate mod.
--
-- The runtime is LuaJIT, so this is Lua 5.1 syntax: no `|`, `&`, `//` or `goto`.
-- Combine command flags with bit.bor(a, b).

local hud = mod.dofile("lib/hud.lua")

local TOGGLE = "toggle_overlay"
local launches = 0

-- Registration happens while the entry script loads -----------------------

local binding, bind_err = mod.input.bind(TOGGLE, "f8", "Toggle starter overlay")
if not binding then
  mod.warn("could not register keybind: " .. tostring(bind_err))
end

config.on_action("reset_counter", function()
  launches = 0
  local ok, err = storage.set("launches", 0)
  if not ok then mod.warn("could not reset counter: " .. tostring(err)) end
  mod.log("launch counter reset")
end)

-- Lifecycle ---------------------------------------------------------------

mod.on_load(function()
  launches = (storage.get("launches", 0) or 0) + 1
  local ok, err = storage.set("launches", launches)
  if not ok then mod.warn("could not save launch counter: " .. tostring(err)) end

  local api = mod.api
  mod.log(("%s v%s loaded (framework API %s.%s), launch #%d"):format(
    mod.name, mod.version,
    tostring(api and api.major or mod.framework_api),
    tostring(api and api.revision or mod.framework_api_revision),
    launches))
end)

mod.on_unload(function()
  mod.log("unloaded")
end)

-- Presentation ------------------------------------------------------------

mod.on_frame(function()
  if mod.input.pressed(TOGGLE) then
    config.set("show_overlay", not config.get("show_overlay", true))
  end
  if not config.get("show_overlay", true) then return end

  hud.draw({
    config.get("message", "Hello from Yule"),
    ("state: %s   tick: %s"):format(mod.ui.state_name(), tostring(mod.game.tick_count())),
    ("launch #%d   [%s] hides this"):format(launches, mod.input.get(TOGGLE) or "unbound"),
  }, {
    corner = config.get("corner", "top_left"),
    scale = config.get("text_scale", 1.0),
  })
end)
