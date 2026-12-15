return function(lab)
  local C = lab.include("common")
  local F = C.F
  lab.section("base")
  for _, th in ipairs(lab.things()) do lab.note(F("thing slot %d ty %d x %.1f y %.1f", th.slot, th.type, th.x, th.y)) end
  lab.note("p0 " .. C.pstr(lab.p(0)) .. " | p1 " .. C.pstr(lab.p(1)))

  lab.section("sword settle")
  lab.reset()
  lab.note("rng2 " .. lab.peek(0x496DA0,0,"u32") .. " seed " .. lab.peek(0x542074,0,"u32"))
  lab.place(0, { x = 700, sword = false }); C.park(lab, 1, 1000, true)
  local a = C.spawn(lab, 760, 135, 0, 0, 0)
  local last = ""
  for t = 1, 80 do
    C.q(lab, 1)
    local s = C.dump(lab, a)
    lab.note(F("t%d %s", t, s))
  end

  lab.section("duck pickup basic")
  lab.reset()
  lab.place(0, { x = 760, sword = false }); C.park(lab, 1, 1000, true)
  local b = C.spawn(lab, 765, 135, 0, 0, 0)
  lab.note("rng2 " .. lab.peek(0x496DA0,0,"u32") .. " seed " .. lab.peek(0x542074,0,"u32"))
  lab.run(60, nil, nil, {log=false, events=true})
  lab.note("before: sword " .. C.dump(lab, b) .. " p0 " .. C.pstr(lab.p(0)))
  lab.run(30, { { 1, 30, "down" }, { 1, 1, "jump" } }, nil, { events = true })
  lab.note("after: p0 " .. C.pstr(lab.p(0)) .. " sword " .. C.dump(lab, b))
  lab.run(40, { { 1, 40, "down" }, { 1, 1, "jump" } }, nil, {})
end
