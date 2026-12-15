-- c7 (ENV=flat): a lethal sword flying across the room border (room x 528..1056), with no leader / P0 leader / P1 leader.
return function(lab)
  local T = lab.include("tl"); local F = string.format
  local function shot(label, x, vx)
    local ptr = lab.spawn_sword(x, 130, vx, -0.5, 0); lab.poke(ptr, 0x89, "u8", 0)
    local last, gone
    lab.run(80, nil, nil, { log = false, each = function(t)
      local s = T.sread(lab, ptr)
      if s.active == 0 or s.ty ~= 2 then gone = gone or t else last = s end
    end })
    lab.note(F("B %s: start %d vx %.0f | last seen %.1f,%.1f | %s | leader %s aroom %s", label, x, vx, last.x, last.y,
      gone and ("freed t" .. gone) or "still there", tostring(lab.leader()), tostring(lab.active_room())))
  end
  local function base(kill)
    lab.reset(); lab.place(0, { x = 760, facing = 1 }); lab.place(1, { x = 824, facing = -1 }); T.clear_swords(lab)
    if kill then lab.kill(kill == "p1" and 1 or 0); lab.run(30, nil, nil, { log = false }); T.clear_swords(lab) end
    return lab.save()
  end
  for _, k in ipairs({ false, "p1", "p0" }) do
    local b = base(k)
    for _, c in ipairs({ { 1030, 4 }, { 1050, 1 }, { 560, -4 }, { 534, -1 } }) do
      lab.load(b); T.clear_swords(lab); shot((k and (k .. " killed") or "no kill"), c[1], c[2])
    end
  end
end
