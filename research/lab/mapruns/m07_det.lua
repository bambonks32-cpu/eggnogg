-- determinism across resets and save/load: kill P1 with the opening fleche, record where it comes back
return { map = 0, settle_ticks = 0, run = function(lab)
  local C = lab.include("common")
  local function trial(tag)
    local back
    lab.run(200, { { 1, 200, "right+up" }, { 8, 8, "attack" } }, nil, { log = false, each = function(t)
      if not back and t > 30 and lab.p(1).state ~= 8 and lab.p(1).x ~= 0 then end
    end })
    local p = lab.p(1)
    lab.note(("%s: tick200 p1 x %.2f y %.2f st %d rng %u seed %s"):format(tag, p.x, p.y, p.state, lab.peek(0x496DA0, 0, "u32"), tostring(mod.game.rng_seed())))
  end
  for i = 1, 3 do lab.reset(); lab.poke(0x542048, 0, "i32", 1); trial("reset" .. i) end
  for i = 1, 2 do lab.reset(); lab.poke(0x542048, 0, "i32", 1); mod.game.set_rng_seed(12345); lab.poke(0x496DA0, 0, "u32", 12345); trial("seeded" .. i) end
  lab.reset(); lab.poke(0x542048, 0, "i32", 1); lab.run(50, { { 1, 200, "right+up" }, { 8, 8, "attack" } }, nil, { log = false })
  local b = lab.save(); local r = lab.peek(0x496DA0, 0, "u32")
  lab.run(150, "right+up", nil, { log = false }); lab.note(("saveload A x %.2f"):format(lab.p(1).x))
  lab.load(b); lab.note(("after load rng %u (saved %u)"):format(lab.peek(0x496DA0, 0, "u32"), r))
  lab.run(150, "right+up", nil, { log = false }); lab.note(("saveload B x %.2f"):format(lab.p(1).x))
end }
