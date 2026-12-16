-- Aim memory: what a throw keeps of the aim of the throw before it.
return function(dev)
  local A, game, things = dev.arcade, dev.game, dev.things
  local id = "r1_highlow"
  dev.wait_until(function() return A.state == "hub" end)
  dev.wait(20)
  A.go(id)
  dev.wait_until(function() return A.room_id == id and A.state == "card" end, 2000)
  dev.wait(20)
  dev.hold("jump", 2)
  dev.wait_until(function() return A.state == "ready" end, 60)
  local room = A.room
  local function fresh()
    A.ask_retry()
    dev.wait(3)
    dev.wait_until(function() return A.state == "ready" end, 60)
    dev.wait(10)
  end
  -- A throw: `wind` is 16 masks' worth of steps; returns the released sword's first velocity.
  local function throw(steps)
    local known = {}
    for _, s in ipairs(game.loose_swords()) do known[("%.2f,%.2f"):format(s.x, s.y)] = true end
    dev.hold("right", 1)
    local v
    for _, st in ipairs(steps) do
      for _ = 1, st[2] do
        dev.hold(st[1], 1)
        if not v then
          for _, s in ipairs(game.loose_swords()) do
            if math.abs(s.vx) > 1 and not known[("%.2f,%.2f"):format(s.prev_x or 0, s.prev_y or 0)] and s.x - game.player(0).x < 14 and s.x - game.player(0).x > 0 then
              v = ("v %.3f %.3f at t%d"):format(s.vx, s.vy, A.tick)
            end
          end
        end
      end
    end
    for _ = 1, 3 do
      if v then break end
      dev.hold("", 1)
      for _, s in ipairs(game.loose_swords()) do
        if math.abs(s.vx) > 1 and s.x - game.player(0).x < 16 and s.x - game.player(0).x > 0 then v = ("v %.3f %.3f at t%d"):format(s.vx, s.vy, A.tick) end
      end
    end
    return v or "no throw"
  end
  local function rearm(wait)
    dev.hold("", wait or 18)
    dev.hold("down jump", 2)
    dev.hold("", 15)
    return game.player(0).sword
  end
  local N, U, D = { { "right attack", 16 } }, { { "right attack up", 16 } }, { { "right attack down", 16 } }
  local function tap(dir, j)      -- neutral, with `dir` held on wind-up tick j (1..15) only
    return { { "right attack", j }, { "right attack " .. dir, 1 }, { "right attack", 15 - j } }
  end
  local function case(label, list)
    fresh()
    local out = {}
    for i, item in ipairs(list) do
      if item == "rearm" then out[#out + 1] = game.player(0).sword and "armed?" or (rearm() and "+" or "no pickup")
      elseif type(item) == "number" then dev.hold("", item)
      elseif type(item) == "string" then dev.hold(item, 2) dev.hold("", 20)
      else out[#out + 1] = throw(item) end
    end
    dev.log(("%-34s %s"):format(label, table.concat(out, " | ")))
  end
  case("N", { N })
  case("U", { U })
  case("D", { D })
  case("D, N", { D, "rearm", N })
  case("U, N", { U, "rearm", N })
  case("D, N, N", { D, "rearm", N, "rearm", N })
  case("U, N, N", { U, "rearm", N, "rearm", N })
  case("D, wait 300, N", { D, "rearm", 300, N })
  case("U, wait 300, N", { U, "rearm", 300, N })
  case("D, U", { D, "rearm", U })
  case("U, D", { U, "rearm", D })
  case("D, jump, N", { D, "rearm", "jump", N })
  case("D, stab, N", { D, "rearm", "attack", N })
  case("D, up in the stance, N", { D, "rearm", "up", N })
  for j = 9, 15 do case(("D, N with up on wind-up tick %d"):format(j), { D, "rearm", tap("up", j) }) end
  for j = 12, 15 do case(("U, N with down on wind-up tick %d"):format(j), { U, "rearm", tap("down", j) }) end
  for j = 12, 15 do case(("N with up on wind-up tick %d"):format(j), { tap("up", j) }) end
  dev.log("## DONE")
end
