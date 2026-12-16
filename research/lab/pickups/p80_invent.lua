-- session 2, part E: sword relay vs armed running; slide through a lit mine (fountain alternative) (MAP=maps/fuse3)
return function(lab)
  local C = lab.include("common")
  local F = C.F
  local ffi = require("ffi")
  local mct = ffi.cast("uint8_t*(__cdecl*)(float,float)", 0x434b30)
  local function tile(x, y, id) local p = mct(x, y); if p ~= nil then p[0] = id end end
  C.reset(lab)
  local S0 = lab.save()
  local MX = 904
  local function fillwater() for c = 20, 22 do tile(528 + 16 * c + 8, 9 * 16 + 8, 1) end end
  local function fuse_present() for _, th in ipairs(lab.things()) do if th.type == 4 then return true end end return false end

  -- A. relay: from x 560 (armed, standing) reach x 560+L armed. Plain run vs throw-run-repick.
  -- B. slide through a lit mine: sword dropped on the mine (fuse lit), P0 unarmed runs from the left and slides across the mine
  lab.section("slide through the fuse")
  for _, side in ipairs({ "left", "right" }) do
    local okk = {}
    for _, RU in ipairs({ 8, 12, 16 }) do for k = 0, 60, 2 do
      lab.load(S0); fillwater()
      local sx = side == "left" and MX - 60 or MX + 60
      lab.place(0, { x = sx, sword = false, facing = side == "left" and 1 or -1 }); lab.place(1, { x = side == "left" and 1040 or 560, sword = true }); C.q(lab, 12)
      local a = C.spawn(lab, MX, 140, 0, 0, 0)
      local lit, got, dead, blast
      local had = false
      local dir = side == "left" and "right" or "left"
      lab.run(200, function(t)
        if not lit then return "" end
        local tt = t - lit
        if tt < k then return "" end
        local b = dir
        if tt >= k + RU then b = b .. "+down"; if tt == k + RU then b = b .. "+jump" end end
        return b
      end, nil, { log = false, each = function(t, lab)
        local f = fuse_present()
        if f and not had then lit = t end
        if had and not f then blast = t end
        had = f
        if lab.p(0).sword and not got then got = t end
        if lab.p(0).dead and not dead then dead = t end
      end, stop = function(t, lab) return blast and t > blast + 5 end })
      okk[#okk + 1] = F("r%d k%d:%s", RU, k, (got and not dead) and ("ok" .. (got - lit)) or (dead and ("X" .. (dead - lit)) or "-"))
    end end
    lab.note(F("from the %s, start running at lit+k (k 0..60), slide RU ticks later (ok = armed and alive, X = died, number = ticks after lighting): %s", side, table.concat(okk, " ")))
  end
end
