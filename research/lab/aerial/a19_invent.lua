-- a19: (H) head-step climb onto a 5-tile wall top; (L) a stab started on the ground that carries off a ledge. map: maps/blank24
return function(lab)
  local G, C, A = lab.include("common3").setup(lab)
  local FY = G.FY
  lab.section("H 5-tile top")
  local found = 0
  for _, vj in ipairs({ 1, 3, 6 }) do
    for _, h0 in ipairs({ 50, 60, 70 }) do
      for k1 = 9, 17, 2 do for k2 = 12, 22, 2 do for k3 = 10, 20, 2 do
        lab.reset()
        G.wall(10, 11, 5) -- top y = 272 (80 px), right face x 720
        lab.place(1, { x = 727, facing = 1, sword = false })
        lab.place(0, { x = 900, facing = -1, sword = false })
        G.run(10)
        lab.place(0, { x = 727, y = FY - h0, vx = 0, vy = 0, facing = -1 })
        lab.poke(0, 0x90, "u8", 3)
        local bt, wjt, wjc, pv, top = nil, {}, 0, 0, 1e9
        G.run(220, function(t)
          if not bt then return "" end
          local last = wjt[#wjt] or bt
          local k = ({ k1, k2, k3 })[#wjt + 1]
          return (k and t == last + k) and "left+jump" or "left"
        end, function(t) return t == vj and "jump" or "" end, { each = function(t)
          local p = lab.p(0)
          if not bt and pv > 0 and p.vy < 0 then bt = t end
          pv = p.vy
          top = math.min(top, p.y)
          local w = C.b(0, 0x90); if w > wjc then wjt[#wjt + 1] = t end; wjc = w
        end })
        local p = lab.p(0)
        if p.grounded and p.y < 280 then
          found = found + 1
          if found <= 5 then lab.note(("H ON TOP: victim jump t%d, drop %d, k %d/%d/%d, bounce t%s, wj %s, end x %.1f y %.1f"):format(vj, h0, k1, k2, k3, tostring(bt), table.concat(wjt, ","), p.x, p.y)) end
        end
      end end end
    end
  end
  lab.note(("H trials ending on the 5-tile top: %d of %d"):format(found, 3 * 3 * 5 * 6 * 6))
  -- reference: alone (no victim), jump + 3 wall jumps, same search
  local alone = 0
  for k0 = 4, 10, 2 do for k1 = 9, 21, 2 do for k2 = 10, 22, 2 do for k3 = 10, 22, 3 do
    lab.reset(); G.wall(10, 11, 5)
    lab.place(1, { x = 1000, facing = 1, sword = false }); lab.place(0, { x = 724, facing = -1, sword = false }); G.run(10)
    local wjt, wjc = {}, 0
    G.run(220, function(t)
      if t == 1 then return "left+jump" end
      local last = wjt[#wjt] or (1 + k0 - k1)
      local k = ({ k1, k2, k3 })[#wjt + 1]
      return (k and t == last + k) and "left+jump" or "left"
    end, nil, { each = function(t) local w = C.b(0, 0x90); if w > wjc then wjt[#wjt + 1] = t end; wjc = w end })
    if lab.p(0).grounded and lab.p(0).y < 280 then alone = alone + 1 end
  end end end end
  lab.note(("H reference without a victim: %d of %d searched climbs end on the 5-tile top"):format(alone, 4 * 7 * 7 * 5))
  ------------------------------------------------------------------ L stab off a ledge
  lab.section("L ledge stab")
  for _, H in ipairs({ 2, 4 }) do
    local cells = {}
    for _, rel in ipairs({ 30, 20, 12, 6, 2 }) do
      for _, dx in ipairs({ 16, 32, 48, 64 }) do
        lab.reset()
        G.plat(0, 15, H) -- edge x 784
        lab.place(0, { x = 650, from_y = 352 - 16 * H - 20, facing = 1, sword = true })
        lab.place(1, { x = 784 + dx, facing = -1, sword = false })
        G.run(20)
        local P, airstab
        local c = G.trial(140, function(t)
          local p = lab.p(0)
          if not P and p.x >= 784 - rel then P = t end
          if not P then return "right" end
          if t == P then return "attack" end -- glide stab: release the direction and attack on the same tick
          return ""
        end, nil, { each = function(t) if C.st(0) == "stab" and not lab.p(0).grounded then airstab = airstab or t end end })
        cells[#cells + 1] = ("%d/%d:%s%s"):format(rel, dx, c, airstab and "~" or "")
      end
    end
    lab.note(("L platform %d tiles: glide stab started rel px before the edge / victim dx past the edge (~ = the stab ran in the air): %s"):format(H, table.concat(cells, " ")))
  end
end
