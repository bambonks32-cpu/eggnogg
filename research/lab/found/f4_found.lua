-- Foundations: the official calls the trainer needs (no FFI used for the actions themselves).
local G = mod.game
local function kv(t)
  local l = {}
  for k, v in pairs(t) do
    if type(v) ~= "table" then l[#l + 1] = tostring(k) .. "=" .. (type(v) == "string" and #v > 24 and ("<" .. #v .. ">") or tostring(v)) end
  end
  table.sort(l)
  return table.concat(l, " ")
end
return function(lab)
  lab.section("A teleport with apply_snapshot")
  lab.reset()
  local s = G.snapshot(0, false)
  s.player.x, s.player.prev_x, s.player.vx = 600, 600, 0
  s.enemy.x, s.enemy.prev_x = 1000, 1000
  local ok, err = G.apply_snapshot(s)
  lab.note(("apply_snapshot -> %s %s | p0.x=%.1f p1.x=%.1f leader=%s"):format(tostring(ok), tostring(err), lab.p(0).x, lab.p(1).x, tostring(lab.leader())))
  lab.run(30, "right", nil, { log = false })
  lab.note(("after 30 ticks right: p0.x=%.1f st=%d p1.x=%.1f"):format(lab.p(0).x, lab.p(0).state, lab.p(1).x))

  lab.section("A2 leader_index")
  for _, li in ipairs({ 0, 1, -1 }) do
    lab.reset()
    local s2 = G.snapshot(0, false)
    s2.leader_index = li
    local ok2, err2 = G.apply_snapshot(s2)
    lab.note(("leader_index=%d -> %s %s | lab.leader=%s native=%s"):format(li, tostring(ok2), tostring(err2), tostring(lab.leader()), tostring(G.native_state().leader)))
  end
  lab.reset()
  local s3 = G.snapshot(0, false)
  s3.leader_index = 0
  G.apply_snapshot(s3)
  lab.run(400, "left", nil, { log = false, events = true })
  lab.note(("leader 0 runs left 400 ticks: p0.x=%.1f room=%d active=%d p1.x=%.1f"):format(lab.p(0).x, lab.p(0).room, lab.active_room(), lab.p(1).x))

  lab.section("A3 airborne teleport with velocity and room change")
  lab.reset()
  local s4 = G.snapshot(0, false)
  s4.player.x, s4.player.prev_x, s4.player.y, s4.player.prev_y, s4.player.vx, s4.player.vy = 300, 300, 80, 80, 1.5, -2
  s4.player.room_index = 0
  local ok4, err4 = G.apply_snapshot(s4)
  lab.note(("to room 0 in the air -> %s %s | p0 x=%.1f y=%.1f room=%d active=%d"):format(tostring(ok4), tostring(err4), lab.p(0).x, lab.p(0).y, lab.p(0).room, lab.active_room()))
  lab.run(60, nil, nil, { log = false, events = true })
  lab.note(("60 ticks later: p0 x=%.1f y=%.1f room=%d active=%d dead=%s"):format(lab.p(0).x, lab.p(0).y, lab.p(0).room, lab.active_room(), tostring(lab.p(0).dead)))

  lab.section("B swords")
  lab.reset()
  local sw = G.sword_snapshot()
  sw.p0_has_sword = false
  local okb, errb = G.apply_sword_snapshot(sw)
  lab.note(("disarm p0 -> %s %s | p0 sword=%s things=%d"):format(tostring(okb), tostring(errb), tostring(lab.p(0).sword), #lab.things()))
  lab.reset()
  lab.place(0, { x = 600 })
  lab.run(40, { {1, 40, "right"}, {12, 40, "attack"} }, nil, { log = false, events = true })
  local sw2 = G.sword_snapshot()
  lab.note("after a throw: " .. kv(sw2) .. " | swords=" .. #sw2.swords)
  for i, rec in ipairs(sw2.swords) do lab.note(("  sword %d: %s"):format(i, kv(rec))) end
  local ents = G.entities()
  for i, e in ipairs(ents) do lab.note(("  entity %d: %s"):format(i, kv(e))) end
  if sw2.swords[1] then
    lab.reset()
    local rec = sw2.swords[1]
    local fresh = G.sword_snapshot()
    local copy = {}
    for k, v in pairs(rec) do copy[k] = v end
    copy.x, copy.y, copy.vx, copy.vy = 700, 100, 0, 0
    if copy.prev_x then copy.prev_x, copy.prev_y = 700, 100 end
    fresh.swords = { copy }
    local okc, errc = G.apply_sword_snapshot(fresh)
    lab.note(("spawn a loose sword from a copied record -> %s %s | things=%d"):format(tostring(okc), tostring(errc), #lab.things()))
    lab.run(60, nil, nil, { log = false, events = true })
    for _, th in ipairs(lab.things()) do lab.note(("  thing slot %d type %d at %.1f,%.1f v %.2f,%.2f"):format(th.slot, th.type, th.x, th.y, th.vx, th.vy)) end
    fresh = G.sword_snapshot()
    fresh.p0_has_sword = true
    fresh.swords = {}
    local okd, errd = G.apply_sword_snapshot(fresh)
    lab.note(("remove all loose swords -> %s %s | things=%d"):format(tostring(okd), tostring(errd), #lab.things()))
  end

  lab.section("C render camera")
  lab.reset()
  local cam = G.camera()
  lab.note("camera before: " .. kv(cam))
  lab.show(3)
  lab.shot("cam_default")
  local okr, errr = G.set_render_camera(760, 120, 2, { hide_go_arrow = true, hide_head_indicators = true })
  lab.note(("set_render_camera zoom 2 -> %s %s"):format(tostring(okr), tostring(errr)))
  lab.show(3)
  lab.shot("cam_zoom2")
  okr, errr = G.set_render_camera(660, 96, 0.5, {})
  lab.note(("set_render_camera zoom 0.5 -> %s %s"):format(tostring(okr), tostring(errr)))
  lab.show(3)
  lab.shot("cam_zoom05")
  G.set_render_camera(792, 111.84, 1, { hide_players = true, hide_pause_button = true })
  lab.show(3)
  lab.shot("cam_hide_players")
  G.clear_render_camera()
  lab.note("screen: " .. tostring(select(1, mod.ui.screen_size())) .. "x" .. tostring(select(2, mod.ui.screen_size())))
end
