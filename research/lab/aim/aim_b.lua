-- Aimed throws from a ledge over water (SKEWER's room): where the sword flies, per aim.
return function(dev)
  local A, game = dev.arcade, dev.game
  dev.wait_until(function() return A.state == "hub" end)
  dev.wait(20)
  A.go("r1_skewer")
  dev.wait_until(function() return A.room_id == "r1_skewer" and A.state == "card" end, 2000)
  dev.wait(20)
  dev.hold("jump", 2)
  dev.wait_until(function() return A.state == "ready" end, 60)
  local room = A.room
  local floor = room.marks[">"][1][2] + 16
  dev.log(("room %d %d  start mark %d %d  floor top y %d"):format(room.x, room.y, room.marks[">"][1][1] - room.x, room.marks[">"][1][2] - room.y, floor - room.y))
  local function throw(label, lead, wind)
    A.ask_retry()
    dev.wait(3)
    dev.wait_until(function() return A.state == "ready" end, 60)
    dev.wait(10)
    for _, step in ipairs(lead) do dev.hold(step[1], step[2]) end
    for _, step in ipairs(wind) do dev.hold(step[1], step[2]) end
    local p = game.player(0)
    local line, seen, t0 = {}, false, A.tick
    for t = 1, 140 do
      local s = game.loose_swords()[1]
      if s and (math.abs(s.vx) > 0.01 or math.abs(s.vy) > 0.01) then
        if not seen then
          seen = true
          dev.log(("%s: released tick %d, player x %.1f (from start %+.1f) state %d; sword at dx %+.1f h %.1f v %.2f %.2f"):format(label, A.tick,
            p.x - room.x, p.x - (room.marks[">"][1][1] + 8), p.state, s.x - p.x, floor - s.y, s.vx, s.vy))
        end
        line[#line + 1] = ("%.2f,%.2f,%.3f,%.3f"):format(s.x - room.x, floor - s.y, s.vx, s.vy)
      elseif seen then
        break
      end
      dev.step()
    end
    dev.log("  " .. table.concat(line, " "))
  end
  local R1 = { { "right", 1 } }
  throw("N  (right 1, right+attack 16)", R1, { { "right attack", 16 } })
  throw("U  (up held with attack)", R1, { { "right attack up", 16 } })
  throw("D  (down held with attack)", R1, { { "right attack down", 16 } })
  dev.log("## DONE")
end
