-- m01: does the package load; what the mod API offers about maps.
local function keys(t)
  local l = {}
  if type(t) ~= "table" then return tostring(t) end
  for k, v in pairs(t) do l[#l + 1] = tostring(k) .. (type(v) == "function" and "()" or "") end
  table.sort(l)
  return table.concat(l, " ")
end

return { settle_ticks = 30, run = function(lab)
  local g = mod.game
  lab.note("api: " .. keys(mod.api))
  if mod.api then
    for k, v in pairs(mod.api) do
      if type(v) ~= "function" and type(v) ~= "table" then lab.note("api." .. k .. " = " .. tostring(v)) end
    end
    if type(mod.api.capabilities) == "table" then lab.note("caps: " .. keys(mod.api.capabilities)) end
  end
  lab.note("mod: " .. keys(mod))
  lab.note("content: " .. keys(mod.content))
  lab.note("interop: " .. keys(mod.interop))
  lab.note("game: " .. keys(g))
  lab.note(("map_count=%s selector=%s"):format(tostring(g.map_count()), tostring(g.get_map_selector())))
  local ms = g.map_size()
  lab.note("map_size: " .. keys(ms) .. " w=" .. tostring(ms and ms.w) .. " h=" .. tostring(ms and ms.h))
  for _, key in ipairs({ "map.trainer_test:target", "map.trainer_test:stone", "map.trainer_test:spring", "map.trainer_test:glass", "target" }) do
    local t = mod.content.find_tile(key)
    lab.note("find_tile " .. key .. " -> " .. (t and (t.key .. " glyph=" .. t.native_glyph .. " coll=" .. t.collision .. " sheet=" .. t.sprite_sheet) or "nil"))
  end
  local fp, n, gen = mod.content.fingerprint()
  lab.note(("fingerprint %s tiles=%s gen=%s owner=%s"):format(tostring(fp), tostring(n), tostring(gen), tostring(mod.content.owner)))
  for _, ns in ipairs({ "map", "map.trainer_test", "trainer_test", "maps" }) do
    local ok, a, b = pcall(mod.interop.require, ns)
    lab.note("interop.require(" .. ns .. ") -> " .. tostring(ok) .. " " .. tostring(a) .. " " .. tostring(b))
  end
  local p0, p1 = lab.p(0), lab.p(1)
  lab.note(("p0 x=%.2f y=%.2f room=%d st=%d sword=%s | p1 x=%.2f y=%.2f room=%d st=%d"):format(
    p0.x, p0.y, p0.room, p0.state, tostring(p0.sword), p1.x, p1.y, p1.room, p1.state))
  lab.note(("active room=%d leader=%s camera=%.1f,%.1f"):format(lab.active_room(), tostring(lab.leader()), lab.camera()))
  local snap = g.snapshot(0, false)
  local sk = {}
  for k, v in pairs(snap) do if type(v) ~= "table" then sk[#sk + 1] = k .. "=" .. tostring(v) end end
  table.sort(sk)
  lab.note("snapshot: " .. table.concat(sk, " "))
  lab.show(30)
  lab.shot("m01_start")
end }
