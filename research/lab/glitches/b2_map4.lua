-- b2: respawn failure on built-in map 4 (score map): leader near a side wall
return { map = 4, run = function(lab)
  local C = lab.include("common")
  local n = lab.note
  n(("scores %s leader %s"):format(table.concat({ lab.scores() }, ","), tostring(lab.leader())))
  local function one(leader, x, y, frz, T)
    lab.reset()
    local v = 1 - leader
    lab.place(leader, { x = x, y = y })
    lab.place(v, { x = 264, y = 127.85 })
    lab.run(2, nil, nil, { log = false })
    lab.kill(v)
    local s0 = { lab.scores() }
    local ev = C.watch(lab, T, nil, nil, { each = function(t, L) if frz then L.poke(leader, 0x0D, "u8", 5) end end })
    local s1 = { lab.scores() }
    local pv = lab.p(v)
    local pl = lab.p(leader)
    n(("leader p%d at %.0f,%.0f%s: %s | end victim %.1f,%.1f dead=%s st=%s; leader %.1f,%.1f dead=%s; scores %d,%d -> %d,%d leader=%s"):format(
      leader, x, y, frz and " frozen" or "", C.evs(ev), pv.x, pv.y, tostring(pv.dead), C.st(lab, v), pl.x, pl.y, tostring(pl.dead),
      s0[1] or -1, s0[2] or -1, s1[1] or -1, s1[2] or -1, tostring(lab.leader())))
  end
  lab.section("P0 leader, right side, frozen in place")
  for c = 22, 32 do
    for _, y in ipairs({ 127.85, 95.85 }) do one(0, 16 * c + 8, y, true, 600) end
  end
  lab.section("P1 leader, left side, frozen")
  for c = 0, 10 do
    for _, y in ipairs({ 127.85, 95.85 }) do one(1, 16 * c + 8, y, true, 600) end
  end
  lab.section("P0 leader not frozen (natural), right side")
  for c = 24, 31 do one(0, 16 * c + 8, 95.85, false, 600) end
end }
