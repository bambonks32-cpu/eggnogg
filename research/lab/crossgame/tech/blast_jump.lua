-- ENV=hazards. Blast jump: jump 10 ticks before a mine explodes while standing 6 px from it: survive and rise ~49 px. XG-MOM-3
return function(lab)
  local MX = lab.spots.mine.on.x
  lab.reset()
  lab.place(1, { x = MX, facing = 1, sword = false })          -- P1 (kept invulnerable) arms the mine
  lab.place(0, { x = MX + 6, facing = 1, sword = false })
  local ft, y0, ymin, dead = nil, nil, 999, false
  lab.run(110, function(t) if ft and t == ft + 45 - 10 then return "jump" end end, nil, { log = false, each = function(t)
    lab.poke(1, 0x7C, "u8", 100)
    if not ft then for _, th in ipairs(lab.things()) do if th.type == 4 then ft = t; y0 = lab.p(0).y end end end
    local p = lab.p(0); if p.dead then dead = true end; if ft and p.y < ymin then ymin = p.y end end })
  local h = y0 and (y0 - ymin) or 0
  lab.note(("blast_jump: height %.0f px (plain jump 24), died=%s -> %s"):format(h, tostring(dead), (h > 40 and not dead) and "WORKS" or "FAILED"))
end
