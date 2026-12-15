-- m07: map registry seen from a mod: selectors, find_tile per package, runtime install with io.
return { settle_ticks = 0, run = function(lab)
  local g = mod.game
  local function keys(t) local l = {} for k, v in pairs(t or {}) do l[#l+1] = tostring(k) .. (type(v) == "function" and "()" or "") end table.sort(l) return table.concat(l, " ") end
  lab.note("map_count=" .. g.map_count() .. " selector=" .. g.get_map_selector())
  lab.note("io=" .. type(io) .. " os=" .. type(os) .. " os.execute=" .. type(os and os.execute) .. " fs: " .. keys(mod.fs) .. " storage: " .. keys(mod.storage))
  for _, id in ipairs({ "trainer_test", "warn_unknown_top", "warn_unknown_rule", "bad_lua_pow", "bad_lua_upvalue", "bad_lua_pairs", "bad_lua_runtime_load", "bad_lua_global_write", "bad_lua_syntax", "bad_lua_unknown_tile", "bad_lua_dup_register", "bad_marker_air", "bad_entity_field", "bad_entity_instance", "bad_lua_big" }) do
    local t = mod.content.find_tile("map." .. id .. ":target")
    lab.note(("find_tile map.%s:target -> %s"):format(id, t and t.key or "nil"))
  end
  local fp, n, gen = mod.content.fingerprint()
  lab.note(("registry: %d tiles gen %s"):format(n, tostring(gen)))
  -- runtime install: copy this package's files into a new folder under maps/ using io
  local src = "maps/multi/trainer_test/"
  local function read(p) local f = io.open(p, "rb") if not f then return nil end local s = f:read("*a") f:close() return s end
  local dj = read(src .. "data.json")
  lab.note("read own package through io: " .. tostring(dj and #dj))
  local ok_mk = false
  if os and os.execute then ok_mk = os.execute("mkdir maps\\rt_install") end
  lab.note("os.execute mkdir -> " .. tostring(ok_mk))
  local wrote = false
  if dj then
    local dj2 = dj:gsub('"id": "trainer_test"', '"id": "rt_install"'):gsub('"name": "Trainer Test"', '"name": "Runtime Install"')
    local f = io.open("maps/rt_install/data.json", "wb")
    if f then
      f:write(dj2) f:close()
      for _, fn in ipairs({ "data.map", "map.lua", "tiles.png", "entities.json" }) do
        local s = read(src .. fn)
        local o = io.open("maps/rt_install/" .. fn, "wb") o:write(s) o:close()
      end
      wrote = true
    end
  end
  lab.note("wrote rt_install: " .. tostring(wrote))
  lab.show(180)
  lab.note("map_count after install=" .. g.map_count())
  lab.show(180)
  local t = mod.content.find_tile("map.rt_install:target")
  lab.note("find_tile map.rt_install:target -> " .. tostring(t and t.key) .. " map_count=" .. g.map_count())
end }
