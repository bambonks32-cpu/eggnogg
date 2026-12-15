-- shared helpers for the spawn scripts: lab.include("common")(lab) returns a table C
return function(lab)
  local C = {}
  C.FLOOR = 143.85
  function C.setseed(s) lab.poke(0x496DA0, 0, "u32", s % 4294967296) end
  function C.seed() return lab.peek(0x496DA0, 0, "u32") end
  function C.mix(i) return (i * 2654435761 + 12345) % 4294967296 end
  function C.inv(i) return lab.peek(i, 0x7C, "i32") end
  function C.frz(i) return lab.peek(i, 0x0D, "u8") end
  function C.hp(i) return lab.peek(i, 0x9A, "i8") end
  function C.wfreeze() return lab.peek(0x542070, 0, "i32") end
  function C.timer(i) return lab.peek(i, 0x18, "i32") end
  function C.leader() return lab.leader() end
  -- count of type-2 things (loose swords)
  function C.nswords()
    local n = 0
    for _, t in ipairs(lab.things()) do if t.type == 2 then n = n + 1 end end
    return n
  end
  function C.ntype(ty)
    local n = 0
    for _, t in ipairs(lab.things()) do if t.type == ty then n = n + 1 end end
    return n
  end
  -- run until player v is alive again (or maxt). Returns info or nil.
  -- info: t (tick of reappearance, counted in this run), x,y,vx,vy,facing,sword,inv, lx,ly (leader after that tick)
  -- land (tick it first stands), vulnerable (first tick with inv==0)
  function C.wait_respawn(v, in0, in1, maxt, opts)
    opts = opts or {}
    local o = 1 - v
    local info
    lab.run(maxt or 400, in0, in1, { log = false, each = function(t)
      local p = lab.p(v)
      if not info and not p.dead then
        local q = lab.p(o)
        info = { t = t, x = p.x, y = p.y, vx = p.vx, vy = p.vy, facing = p.facing, sword = p.sword, inv = C.inv(v),
          frz = C.frz(v), lx = q.x, ly = q.y, lst = q.state, st = p.state }
      elseif info then
        if not info.land and p.grounded then info.land = t end
        if not info.vul and C.inv(v) == 0 then info.vul = t end
      end
    end, stop = function(t)
      return info ~= nil and info.land ~= nil and info.vul ~= nil and t >= info.t + (opts.extra or 0)
    end })
    return info
  end
  function C.hist_str(h)
    local ks = {}
    for k in pairs(h) do ks[#ks + 1] = k end
    table.sort(ks, function(a, b) return tonumber(a) and tonumber(b) and tonumber(a) < tonumber(b) or (not (tonumber(a) and tonumber(b)) and tostring(a) < tostring(b)) end)
    local parts = {}
    for _, k in ipairs(ks) do parts[#parts + 1] = ("%s:%d"):format(tostring(k), h[k]) end
    return table.concat(parts, " ")
  end
  function C.add(h, k) h[k] = (h[k] or 0) + 1 end
  return C
end
