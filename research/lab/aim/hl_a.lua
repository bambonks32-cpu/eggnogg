-- HIGH AND LOW: three throws from the pile in every order; which eggs each one pops.
return function(dev)
  local A, game, things = dev.arcade, dev.game, dev.things
  local id = "r1_highlow"
  dev.wait_until(function() return A.state == "hub" end)
  dev.wait(20)
  A.go(id)
  dev.wait_until(function() return A.room_id == id and A.state == "card" end, 2000)
  dev.wait(30)
  dev.shot("hl_card")
  dev.hold("jump", 2)
  dev.wait_until(function() return A.state == "ready" end, 60)
  dev.wait(20)
  dev.shot("hl_ready")
  local room = A.room
  local function cell(e) return ("%d,%d"):format((e.x - room.x - 8) / 16, (e.y - room.y - 8) / 16) end
  local function alive()
    local out = {}
    for _, e in ipairs(things.eggs) do if e.alive then out[#out + 1] = cell(e) end end
    return table.concat(out, " ")
  end
  local AIM = { N = "right attack", U = "right attack up", D = "right attack down" }
  local function run(order, shots)
    A.ask_retry()
    dev.wait(3)
    dev.wait_until(function() return A.state == "ready" end, 60)
    dev.wait(10)
    local log = {}
    for i = 1, 3 do
      local aim = order:sub(i, i)
      local before = things.left
      dev.hold("right", 1)
      dev.hold(AIM[aim], 16)
      local p = game.player(0)
      log[#log + 1] = ("%s: released t%d from x %.1f"):format(aim, A.tick, p.x - room.x)
      if shots then dev.wait(8) dev.shot("hl_" .. order .. i) dev.wait(7) else dev.wait(15) end
      if i < 3 then
        dev.hold("down jump", 2)
        log[#log + 1] = ("  duck t%d: sword %s, loose %d"):format(A.tick, tostring(game.player(0).sword), #game.loose_swords())
        dev.wait(15)
      end
    end
    dev.wait(70)
    local pops = {}
    for _, e in ipairs(things.eggs) do if not e.alive then pops[#pops + 1] = cell(e) .. (e.by and e.by:sub(1, 1) or "?") end end
    dev.log(order .. " | " .. table.concat(log, " | "))
    dev.log(("   left %d of %d: %s   state %s"):format(things.left, things.total, alive(), A.state))
    if shots then dev.shot("hl_" .. order .. "_end") end
  end
  run("DUN", true)
  for _, order in ipairs({ "DNU", "UDN", "UND", "NDU", "NUD" }) do run(order) end
  -- one throw each alone, from the start: what it takes
  for _, aim in ipairs({ "N", "U", "D" }) do
    A.ask_retry()
    dev.wait(3)
    dev.wait_until(function() return A.state == "ready" end, 60)
    dev.wait(10)
    dev.hold("right", 1)
    dev.hold(AIM[aim], 16)
    dev.wait(90)
    local pops = {}
    for _, e in ipairs(things.eggs) do if not e.alive then pops[#pops + 1] = cell(e) end end
    dev.log(("alone %s: popped %s"):format(aim, table.concat(pops, " ")))
  end
  dev.log("## DONE")
end
