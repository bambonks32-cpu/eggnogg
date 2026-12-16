-- Session 2, Q6/Q7: hurtbox over time. For each animation of the victim (p1) and each tick k of it, a lethal loose
-- sword is put at (victim x, victim y + dy) moving the way the victim faces (so it comes from behind: never blocked),
-- and we look whether the victim dies within 2 ticks. Row string: one char per dy from -14 to +6 step 2:
-- '#' killed, 'c' caught the sword, '.' survived. Also prints state, sprite, inv, y.
-- Run on maps/geo_wall (wall face x 1472) through run_geo.sh.
return function(lab)
  local C = lab.include("c2"); C.init(lab)
  local DY = lab.range(-14, 6, 2)

  local function F(spec)
    if spec == nil then return function() return nil end end
    if type(spec) == "string" then return function() return spec end end
    if type(spec) == "function" then return spec end
    return function(t)
      local s = {}
      for _, seg in ipairs(spec) do if t >= seg[1] and t <= seg[2] then s[#s + 1] = seg[3] end end
      return #s > 0 and table.concat(s, "+") or nil
    end
  end

  -- animations: name, setup() -> (in0 spec, in1 spec), length
  local A = {}
  local function add(name, n, setup) A[#A + 1] = { name, n, setup } end
  local function base(xv, swv, xa, swa, fa)
    lab.reset()
    C.put(0, xa or 1100, fa or 1, swa == nil and true or swa)
    C.put(1, xv, -1, swv)
    lab.run(22, nil, nil, { log = false })
  end
  add("A standing jump", 42, function() base(1300, true) return nil, { { 1, 1, "jump" } } end)
  add("A running jump (run 20, jump)", 50, function() base(1400, true) return nil, { { 1, 60, "left" }, { 20, 20, "jump" } } end)
  add("U standing jump", 42, function() base(1300, false) return nil, { { 1, 1, "jump" } } end)
  add("A duck (down+jump t1, release t20)", 30, function() base(1300, true) return nil, { { 1, 19, "down" }, { 1, 1, "jump" } } end)
  add("U duck (down+jump t1, release t20)", 30, function() base(1300, false) return nil, { { 1, 19, "down" }, { 1, 1, "jump" } } end)
  add("A slide (run 20, slide t20)", 40, function() base(1450, true) return nil, { { 1, 60, "left" }, { 20, 60, "down" }, { 20, 20, "jump" } } end)
  add("A turn (run left 20, then right)", 30, function() base(1450, true) return nil, { { 1, 19, "left" }, { 20, 60, "right" } } end)
  add("A stab mid", 26, function() base(1300, true) return nil, { { 1, 1, "attack" } } end)
  add("A stab high", 26, function() base(1300, true) return nil, { { 1, 30, "up" }, { 6, 6, "attack" } } end)
  add("A fleche (run 20)", 52, function() base(1450, true) return nil, { { 1, 60, "left" }, { 20, 20, "attack" } } end)
  add("A throw (run 20, hold)", 52, function() base(1450, true) return nil, { { 1, 60, "left" }, { 20, 40, "attack" } } end)
  add("U punch", 22, function() base(1300, false) return nil, { { 1, 1, "attack" } } end)
  add("U kick", 26, function() base(1300, false) return nil, { { 1, 1, "attack" } } end)
  add("U hop kick (run 20)", 44, function() base(1450, false) return nil, { { 1, 60, "left" }, { 20, 20, "attack" } } end)
  add("U air kick (jump, k8)", 40, function() base(1300, false) return nil, { { 1, 1, "jump" }, { 9, 9, "attack" } } end)
  add("U kicked (stun), p0 kick up gap 28", 40, function() base(1300, false, 1272, false) return { { 1, 60, "up" }, { 9, 9, "attack" } }, nil end)
  add("A offbalanced (p0 stab H into mid bind gap 20)", 45, function() base(1300, true, 1280, true) return { { 1, 60, "up" }, { 8, 8, "attack" } }, nil end)
  add("A wall cling (run right into wall, jump)", 40, function() base(1440, true) return nil, { { 1, 60, "right" }, { 20, 20, "jump" } } end)
  add("A fall 40 px and land", 30, function() base(1300, true); lab.place(1, { x = 1300, y = 100, facing = -1 }) return nil, nil end)
  add("A squashed (p0 dropped on head)", 40, function() base(1300, true); lab.place(0, { x = 1300, y = 100, facing = 1 }) return nil, nil end)
  add("A respawn (kill, scan from 115)", 30, function() base(1300, true); lab.kill(1); lab.run(114, nil, nil, { log = false }) return nil, nil end)

  for _, an in ipairs(A) do
    lab.section(an[1])
    local lines = {}
    for k = 1, an[2] do
      local row = {}
      local info
      for _, dy in ipairs(DY) do
        local i0, i1 = an[3]()
        local f0, f1 = F(i0), F(i1)
        lab.run(k, f0, f1, { log = false })
        local p = lab.p(1)
        if not info then info = ("%-6s sp%-2d inv%-2d y%.1f x%.1f sw%d f%d"):format(C.stname(1), p.sprite, C.inv(1), p.y, p.x, p.sword and 1 or 0, p.facing) end
        if p.dead then row[#row + 1] = "x" else
          local f = p.facing
          local s = lab.spawn_sword(p.x - f * 1, p.y + dy, f * 1.0, 0, 0)
          for _, th in ipairs(lab.things()) do if th.type == 2 then lab.poke(th.ptr, 0x89, "u8", 0) end end
          local hadsw = p.sword
          lab.run(2, function(t) return f0(k + t) end, function(t) return f1(k + t) end, { log = false })
          local q = lab.p(1)
          if q.dead then row[#row + 1] = "#" elseif q.sword and not hadsw then row[#row + 1] = "c" else row[#row + 1] = "." end
        end
      end
      lab.note(("B %-44s k%-2d %s | %s"):format(an[1], k, table.concat(row), info))
    end
  end
end
