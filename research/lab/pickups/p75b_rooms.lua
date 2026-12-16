-- session 2, part F: loadout per map mode, unarmed leader entering a room (MAP=maps/rooms9 / rooms9k)
return function(lab)
  local C = lab.include("common")
  local F = C.F
  C.reset(lab)
  local S0 = lab.save()
  local function swl()
    local l = {}
    for _, th in ipairs(lab.things()) do if th.type == 2 then local r = C.sread(lab, th.ptr); l[#l + 1] = F("s%d(%.0f,%.0f)", th.slot, r.x, r.y) end end
    return #l .. ": " .. table.concat(l, " ")
  end
  local function pl(i) local p = lab.p(i); return F("P%d x%.0f sw%s st%d dead%s", i, p.x, tostring(p.sword), p.state, tostring(p.dead)) end
  lab.note("start: " .. pl(0) .. " | " .. pl(1) .. " | swords " .. swl())
  lab.kill(0); lab.run(125, nil, nil, { log = false })
  lab.note("P0 killed, +125: " .. pl(0) .. " | swords " .. swl())
  -- unarmed leader enters the next room and stops
  for _, armed1 in ipairs({ true, false }) do
    lab.load(S0)
    lab.kill(1)
    lab.place(0, { x = 1540, sword = false }); C.q(lab, 3)
    local cross
    lab.run(200, function(t) if cross then return "" end return "right" end, nil, { log = false, each = function(t, lab)
      if not cross and lab.p(0).x >= 1584 then cross = t end
    end, stop = function(t, lab) return cross and t > cross + 80 end })
    lab.note(F("unarmed leader crossed at %s and stopped: %s | %s | swords %s", tostring(cross), pl(0), pl(1), swl()))
  end
  -- unarmed non-leader: P1 unarmed and dead; P0 armed crosses; does P1 come back armed in the new room?
  lab.load(S0)
  lab.place(1, { sword = false }); C.q(lab, 2)
  lab.kill(1)
  local cross
  lab.run(400, function(t) if cross then return "" end return "right" end, nil, { log = false, each = function(t, lab)
    if not cross and lab.p(0).x >= 1584 then cross = t end
  end, stop = function(t, lab) return cross and t > cross + 80 end })
  lab.note(F("P1 dead (unarmed), P0 crossed at %s: %s | %s | swords %s", tostring(cross), pl(0), pl(1), swl()))
  -- a carried sword persists: P0 armed crossing keeps it (seen), and a sword thrown just before the edge
  lab.load(S0)
  lab.kill(1)
  lab.place(0, { x = 1480, sword = true }); C.q(lab, 3)
  cross = nil
  local relx
  lab.run(300, function(t) if t == 1 then return "right" end if t <= 17 then return "right+attack" end return cross and "" or "right" end, nil, { log = false, each = function(t, lab)
    if not relx and not lab.p(0).sword then relx = lab.p(0).x end
    if not cross and lab.p(0).x >= 1584 then cross = t end
  end, stop = function(t, lab) return cross and t > cross + 60 end })
  lab.note(F("P0 threw at x %.0f toward the edge, then crossed at %s: %s | swords %s", relx or -1, tostring(cross), pl(0), swl()))
end
