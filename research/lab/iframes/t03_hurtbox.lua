-- MAP=map_ifr. Hurtbox maps per posture with a lethal loose sword, plus the sprite box table.
return function(lab)
  local C = lab.include("common"); C.init(lab)
  local P = lab.include("postures"); P.init(lab, C)
  local ffi = require("ffi")
  local function f32(a) return tonumber(ffi.cast("float*", a)[0]) end
  local function i16(a) return tonumber(ffi.cast("int16_t*", a)[0]) end

  lab.section("constants")
  for _, a in ipairs({ 0x44ae00, 0x44ae0c, 0x44adfc, 0x44ae28, 0x44ade4, 0x44adc8 }) do
    lab.note(("const %x = %g"):format(a, f32(a)))
  end
  local sprites = tonumber(ffi.cast("uint32_t*", 0x55a140)[0])
  local function sbox(s) local r = sprites + s * 0x1c return i16(r + 6), i16(r + 0xa), i16(r + 0xe), i16(r + 4), i16(r + 8), i16(r + 0xc) end
  for s = 0, 70 do
    local h, oy, H, a4, a8, ac = sbox(s)
    -- top relative to feet = oy - (H*0.5+1); bottom = top + h
    local top = oy - (H * 0.5 + 1)
    lab.note(("sprite %d: h=%d oy=%d H=%d (+4=%d +8=%d +c=%d) -> box y %.1f..%.1f rel feet"):format(s, h, oy, H, a4, a8, ac, top, top + h))
  end

  local DX = lab.range(-14, 14)
  local DY = lab.range(-44, 6)
  local function sweep(name, blob, toward)
    local cells = {}
    local kills = 0
    for _, dy in ipairs(DY) do
      local row = {}
      for _, dx in ipairs(DX) do
        lab.load(blob)
        lab.poke(1, 0x7C, "i32", 0)
        local v = lab.p(1)
        local f = v.facing
        local svx = toward and -f or f
        local sx = v.x + v.vx + f * dx
        local sy = v.y + v.vy + 0.15 + dy
        local sw = lab.spawn_sword(sx - svx, sy, svx, -0.075, 0)
        lab.poke(sw, 0x89, "u8", 0)
        lab.run(1, nil, nil, { log = false })
        local ch = "."
        if C.hp(1) < 100 or lab.p(1).dead then ch = "#"; kills = kills + 1
        elseif lab.peek(sw, 0x88, "u8") == 1 or (lab.peek(sw, 0x34, "f32") * svx < 0) then ch = "b" end
        row[#row + 1] = ch
      end
      cells[#cells + 1] = row
    end
    return cells, kills
  end

  for _, pz in ipairs(P.list) do
    pz.fn()
    local blob = lab.save()
    local v = lab.p(1)
    local h, oy, H = sbox(v.sprite)
    local half = v.sword and 6 or 4
    local top = oy - (H * 0.5 + 1)
    lab.section("hurtbox " .. pz.name)
    lab.note(("POSTURE %s: st%d sprite %d facing %d sword %s x%.1f y%.1f vx%.2f vy%.2f inv%d | predicted box x -%d..+%d, y %.1f..%.1f"):format(
      pz.name, v.state, v.sprite, v.facing, tostring(v.sword), v.x, v.y, v.vx, v.vy, C.inv(1), half, half, top, top + h))
    for pass = 1, 2 do
      local cells, kills = sweep(pz.name, blob, pass == 2)
      -- bounding box of '#'
      local x0, x1, y0, y1 = 99, -99, 99, -99
      for r, row in ipairs(cells) do for c, ch in ipairs(row) do if ch == "#" then
        x0 = math.min(x0, DX[c]); x1 = math.max(x1, DX[c]); y0 = math.min(y0, DY[r]); y1 = math.max(y1, DY[r]) end end end
      lab.note(("MAP %s pass=%s kills=%d measured box dx %d..%d dy %d..%d (front = +dx)"):format(
        pz.name, pass == 1 and "from-behind(no block)" or "toward-front", kills, x0, x1, y0, y1))
      local head = {}
      for _, dx in ipairs(DX) do head[#head + 1] = (dx == 0) and "|" or (dx % 5 == 0 and "+" or " ") end
      lab.note("      " .. table.concat(head))
      for r, row in ipairs(cells) do
        local s = table.concat(row)
        if s:find("[#b]") or DY[r] == 0 then lab.note(("%5d %s"):format(DY[r], s)) end
      end
    end
  end
end
