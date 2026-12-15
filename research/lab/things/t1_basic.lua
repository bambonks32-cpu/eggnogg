-- basic throw / stab exploration on maps/flat
local function swords(lab)
  local l = {}
  for _, th in ipairs(lab.things()) do if th.type == 2 then l[#l+1] = th end end
  return l
end
local function watch_release(lab, label)
  local seen = {}
  for _, s in ipairs(swords(lab)) do seen[s.ptr] = true end
  return function(t, lab)
    for _, s in ipairs(swords(lab)) do
      if not seen[s.ptr] then
        seen[s.ptr] = true
        local p = lab.p(0)
        lab.note(("%s RELEASE t=%d sword x=%.2f y=%.2f vx=%.3f vy=%.3f cd=%d | p0 x=%.2f y=%.2f vx=%.3f vy=%.3f st=%d"):format(
          label, t, s.x, s.y, s.vx, s.vy, lab.peek(s.ptr, 0x89), p.x, p.y, p.vx, p.vy, p.state))
      end
    end
  end
end

return function(lab)
  local function setup()
    lab.reset()
    lab.place(0, { x = 600, from_y = 40, facing = 1, sword = true })
    lab.place(1, { x = 1020, from_y = 40, facing = -1, sword = true })
    lab.run(10, nil, nil, { log = false })
  end
  setup()
  lab.section("stand tap attack")
  lab.run(40, { {1, 1, "attack"} }, nil, { raw = true })

  setup()
  lab.section("stand hold attack")
  lab.run(40, { {1, 40, "attack"} }, nil, { each = watch_release(lab, "standhold") })

  setup()
  lab.section("run then hold attack")
  lab.run(60, { {1, 60, "right"}, {10, 60, "attack"} }, nil, { raw = true, things = true, each = watch_release(lab, "run10") })

  for _, aim in ipairs({ "", "up", "down" }) do
    for _, pre in ipairs({ 0, 5, 15 }) do
      setup()
      lab.section("runthrow aim=" .. aim .. " pre=" .. pre)
      -- run 10 ticks; aim held from tick 10-pre (or from attack); attack from 10
      local segs = { {1, 60, "right"}, {10, 40, "attack"} }
      if aim ~= "" then segs[#segs+1] = { math.max(1, 10 - pre), 40, aim } end
      lab.run(60, segs, nil, { each = watch_release(lab, "aim=" .. aim .. " pre=" .. pre) })
    end
  end

  setup()
  lab.section("jump straight then attack")
  lab.run(60, { {1, 1, "jump"}, {5, 30, "attack"} }, nil, { each = watch_release(lab, "jumpneutral") })

  setup()
  lab.section("run jump attack")
  lab.run(80, { {1, 80, "right"}, {10, 10, "jump"}, {14, 40, "attack"} }, nil, { things = true, each = watch_release(lab, "runjump") })
end
