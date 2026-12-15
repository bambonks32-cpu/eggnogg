-- Shared helpers for the map-capability scripts.
local C = {}
local ffi = require("ffi")

-- Read map.state out of a full-state blob (the map-script snapshot sits at offset 252).
-- Entry layout (map_script.h): in_use u8, type u8, key_len u8, string_len u8, bool u8,
-- pad[3], double number, key[32], string[64]  (112 bytes).
function C.state(blob)
  blob = blob or mod.game.full_state_blob()
  local out = {}
  local buf = ffi.cast("const uint8_t*", blob)
  local limit = math.min(#blob, 252 + 30000)
  -- scan for entries: in_use==1, type 1..3, key_len 1..31, reserved zero
  local i = 252
  while i < limit - 112 do
    local b0, ty, kl, sl = buf[i], buf[i + 1], buf[i + 2], buf[i + 3]
    if b0 == 1 and ty >= 1 and ty <= 3 and kl >= 1 and kl <= 31 and sl <= 63
      and buf[i + 5] == 0 and buf[i + 6] == 0 and buf[i + 7] == 0 then
      local key = ffi.string(buf + i + 16, kl)
      if key:match("^[%w_]+$") and buf[i + 16 + kl] == 0 then
        local v
        if ty == 1 then v = buf[i + 4] ~= 0
        elseif ty == 2 then v = ffi.cast("const double*", buf + i + 8)[0]
        else v = ffi.string(buf + i + 48, sl) end
        out[key] = v
        i = i + 112
      else
        i = i + 1
      end
    else
      i = i + 1
    end
  end
  return out
end

function C.fmt_state(st, keys)
  local l = {}
  if keys then
    for _, k in ipairs(keys) do l[#l + 1] = k .. "=" .. tostring(st[k]) end
  else
    for k, v in pairs(st) do l[#l + 1] = k .. "=" .. tostring(v) end
    table.sort(l)
  end
  return table.concat(l, " ")
end

-- Send a command to trainer_map.lua: player 2 at the top of chamber B, column = command.
function C.cmd(lab, n, hold)
  local p1 = lab.p(1)
  local save = { x = p1.x, y = p1.y }
  lab.place(1, { x = 528 + 16 * n + 8, y = 40, vx = 0, vy = 0 })
  lab.run(hold or 1, nil, nil, { log = false })
  return save
end

return C
