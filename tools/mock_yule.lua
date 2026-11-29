-- Offline smoke test for a Yule mod: luajit tools/mock_yule.lua mods/<folder>
--
-- Runs the mod's entry script against a fake Yule API, then fires its callbacks
-- once. This catches syntax errors, misspelled locals and calls on nil values.
-- It does NOT prove the mod works in the game: every API call here is a stub.

local mod_dir = assert(arg[1], "usage: luajit tools/mock_yule.lua mods/<folder>")

local function read(path)
  local f = assert(io.open(path, "rb"), "cannot open " .. path)
  local text = f:read("*a"); f:close(); return text
end

local manifest = read(mod_dir .. "/mod.json")
local function field(name) return manifest:match('"' .. name .. '"%s*:%s*"([^"]*)"') end
local entry = assert(field("entry"), "mod.json has no entry")

local calls, handlers, actions = {}, {}, {}
local config_values, storage_values, pressed = {}, {}, false

-- Any function we did not model: record the call and return nothing.
local function stub_table(prefix, known)
  return setmetatable(known or {}, { __index = function(t, key)
    local full = prefix .. "." .. key
    local fn = function() calls[full] = (calls[full] or 0) + 1 end
    rawset(t, key, fn); return fn
  end })
end

local function register(kind) return function(fn) handlers[kind] = handlers[kind] or {}; table.insert(handlers[kind], fn) end end

local env = setmetatable({}, { __index = _G })
local mod = stub_table("mod", {
  id = field("id"), name = field("name"), version = field("version"),
  framework_api = 1, framework_api_revision = 15,
  api = { major = 1, revision = 15, capabilities = {}, has = function() return true end },
  log = function(m) print("[log]  " .. tostring(m)) end,
  warn = function(m) print("[warn] " .. tostring(m)) end,
  error = function(m) print("[err]  " .. tostring(m)) end,
  on_load = register("load"), on_unload = register("unload"), on_frame = register("frame"),
  on_tick = register("tick"), on_tick_post = register("tick_post"), on_event = register("event"),
  get_path = function(rel) return mod_dir .. "/" .. (rel or "") end,
})
mod.dofile = function(rel)
  local chunk = assert(loadfile(mod_dir .. "/" .. rel)); setfenv(chunk, env); return chunk()
end
mod.input = stub_table("mod.input", {
  bind = function(_, default) return default or "unbound" end,
  get = function() return "f8" end,
  pressed = function() return pressed end,
  down = function() return false end, released = function() return false end,
})
mod.ui = stub_table("mod.ui", {
  screen_size = function() return 1280, 720 end,
  measure_text = function(text, scale) return #tostring(text) * 8 * (scale or 1), 8 * (scale or 1) end,
  readable_scale = function(s) return s or 1 end,
  state_name = function() return "main" end,
  mouse_pos = function() return 0, 0 end,
})
mod.game = stub_table("mod.game", { tick_count = function() return 0 end })
mod.audio, mod.assets, mod.online = stub_table("mod.audio"), stub_table("mod.assets"), stub_table("mod.online")
env.mod = mod
env.config = stub_table("config", {
  get = function(key, default) local v = config_values[key]; if v == nil then return default end; return v end,
  set = function(key, value) config_values[key] = value; return true end,
  on_action = function(key, fn) actions[key] = fn end,
})
env.storage = stub_table("storage", {
  get = function(key, default) local v = storage_values[key]; if v == nil then return default end; return v end,
  set = function(key, value) storage_values[key] = value; return true end,
})
mod.storage = env.storage
env.interop = stub_table("interop")

local function fire(kind, ...)
  for _, fn in ipairs(handlers[kind] or {}) do fn(...) end
end

local chunk = assert(loadfile(mod_dir .. "/" .. entry)); setfenv(chunk, env); chunk()
fire("load")
fire("frame")
pressed = true; fire("frame"); pressed = false   -- simulate one key press
fire("frame")
fire("tick"); fire("tick_post")
for key, fn in pairs(actions) do print("[action] " .. key); fn() end
fire("unload")

local names = {}
for name in pairs(calls) do names[#names + 1] = name end
table.sort(names)
print("stubbed (unmodelled) API calls: " .. (#names > 0 and table.concat(names, ", ") or "none"))
print("mock run finished without Lua errors")
