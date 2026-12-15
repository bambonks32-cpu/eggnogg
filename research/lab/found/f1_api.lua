-- Foundations 1: what the installed Yule exposes, and the shape of its snapshots.
local function keys(t)
  local l = {}
  for k, v in pairs(t) do l[#l + 1] = tostring(k) .. ":" .. type(v):sub(1, 1) end
  table.sort(l)
  return table.concat(l, " ")
end
local function dump(lab, name, v, depth, seen)
  depth = depth or 0
  if type(v) ~= "table" then lab.note(("%s%s = %s"):format(("  "):rep(depth), name, tostring(v))); return end
  if depth > 3 then lab.note(("  "):rep(depth) .. name .. " = {...}"); return end
  local ks = {}
  for k in pairs(v) do ks[#ks + 1] = k end
  table.sort(ks, function(a, b) return tostring(a) < tostring(b) end)
  local flat, has_table = {}, false
  for _, k in ipairs(ks) do
    local x = v[k]
    if type(x) == "table" then has_table = true
    elseif type(x) == "string" and #x > 40 then flat[#flat + 1] = tostring(k) .. "=<str " .. #x .. ">"
    else flat[#flat + 1] = tostring(k) .. "=" .. tostring(x) end
  end
  lab.note(("%s%s {%s}"):format(("  "):rep(depth), name, table.concat(flat, " ")))
  if has_table then
    local n = 0
    for _, k in ipairs(ks) do
      if type(v[k]) == "table" then
        n = n + 1
        if n <= 6 then dump(lab, tostring(k), v[k], depth + 1) end
      end
    end
    if n > 6 then lab.note(("  "):rep(depth + 1) .. "... " .. (n - 6) .. " more tables") end
  end
end
return function(lab)
  lab.section("api names")
  lab.note("mod: " .. keys(mod))
  for _, n in ipairs({ "game", "audio", "ui", "gfx", "draw", "input", "storage", "http", "net", "fs", "json", "menu", "text", "camera", "debug", "online" }) do
    if type(mod[n]) == "table" then lab.note("mod." .. n .. ": " .. keys(mod[n])) end
  end
  lab.note("version: " .. tostring(mod.version or (mod.get_version and mod.get_version()) or "?"))
  lab.section("snapshot")
  local s = mod.game.snapshot(0, false)
  dump(lab, "snapshot(0,false)", s)
  lab.section("sword_snapshot")
  dump(lab, "sword_snapshot", mod.game.sword_snapshot())
  lab.section("entities")
  local ok, e = pcall(mod.game.entities)
  dump(lab, "entities", ok and e or tostring(e))
  lab.section("native_state")
  local ok2, ns = pcall(mod.game.native_state)
  dump(lab, "native_state", ok2 and ns or tostring(ns))
  lab.section("camera")
  local ok3, c = pcall(mod.game.camera)
  dump(lab, "camera", ok3 and c or tostring(c))
  local ok4, l = pcall(mod.game.combat_ledger)
  dump(lab, "combat_ledger", ok4 and l or tostring(l))
  for _, f in ipairs({ "map_count", "map_size", "map_selector", "get_map_selector", "map_name", "map_id", "map_info", "tick_count", "state" }) do
    if mod.game[f] then
      local ok5, a, b, c2 = pcall(mod.game[f])
      lab.note(("game.%s() -> %s %s %s %s"):format(f, tostring(ok5), tostring(a), tostring(b), tostring(c2)))
    end
  end
end
