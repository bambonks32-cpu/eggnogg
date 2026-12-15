local function keys(t)
  local l = {}
  for k, v in pairs(t) do l[#l + 1] = tostring(k) .. ":" .. (type(v) == "function" and "f" or type(v) == "table" and "t" or tostring(v)) end
  table.sort(l)
  return table.concat(l, " ")
end
return function(lab)
  lab.section("more api")
  for _, n in ipairs({ "anim", "api", "assets", "console", "content", "font", "interop", "texture" }) do
    if type(mod[n]) == "table" then lab.note("mod." .. n .. ": " .. keys(mod[n])) end
  end
  lab.note(("framework_api=%s rev=%s id=%s"):format(tostring(mod.framework_api), tostring(mod.framework_api_revision), tostring(mod.id)))
  local ms = mod.game.map_size()
  lab.note("map_size: " .. keys(ms))
  for sel = 0, 6 do
    local ok, a = pcall(mod.game.map_size, sel)
    lab.note(("map_size(%d) -> %s %s"):format(sel, tostring(ok), type(a) == "table" and keys(a) or tostring(a)))
  end
  local ok, st = pcall(mod.audio.status)
  lab.note("audio.status: " .. (ok and type(st) == "table" and keys(st) or tostring(st)))
  local ok2, is = pcall(mod.game.input_status, 0)
  lab.note("input_status(0): " .. (ok2 and type(is) == "table" and keys(is) or tostring(is)))
  local ok3, os_ = pcall(mod.online.status)
  lab.note("online.status: " .. (ok3 and type(os_) == "table" and keys(os_) or tostring(os_)))
  lab.note("io=" .. tostring(io ~= nil) .. " os=" .. tostring(os ~= nil) .. " ffi=" .. tostring(pcall(require, "ffi")) .. " jit=" .. tostring(jit and jit.version))
  if mod.api then for k, v in pairs(mod.api) do if type(v) == "table" then lab.note("mod.api." .. k .. ": " .. keys(v)) end end end
end
