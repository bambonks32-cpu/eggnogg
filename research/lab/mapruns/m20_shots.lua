-- Map 4: shot map. Player 1 dead and held far away (x 20, y 400). Player 0 placed standing at x (on the highest
-- floor there), facing right, armed; standing throw (right+attack on tick 1, attack held to tick 15, aim on the
-- last a ticks). Cell: tick of the point, or '-' (no point within 200 ticks), 'D' player 0 died first.
return { map = 4, settle_ticks = 0, run = function(lab)
  local C = lab.include("common")
  local function far()
    lab.poke(1, 0x78, "u8", 8); lab.poke(1, 0x18, "i32", 100); lab.poke(1, 0x0D, "u8", 0)
    lab.poke(1, 0x24, "f32", 20); lab.poke(1, 0x2C, "f32", 20); lab.poke(1, 0x28, "f32", 400); lab.poke(1, 0x30, "f32", 400)
    lab.poke(1, 0x34, "f32", 0); lab.poke(1, 0x38, "f32", 0); lab.poke(1, 0x12, "u8", 1)
  end
  local aims = { { "N", "", 0 } }
  for a = 1, 5 do aims[#aims + 1] = { "U" .. a, "+up", a } end
  for a = 1, 5 do aims[#aims + 1] = { "D" .. a, "+down", a } end
  for _, jumpk in ipairs({ 0, 8, 14 }) do
    for x = 200, 470, 6 do
      local row, y0 = {}, nil
      for _, A in ipairs(aims) do
        C.start(lab, {}); lab.kill(1); far()
        lab.place(0, { x = x, facing = 1, sword = true }); lab.run(3, "", function() far() return "" end, { log = false })
        y0 = lab.p(0).y
        local s0 = lab.peek(0x55A314, 0, "i32")
        local got, died, thrown
        lab.run(200, function(t)
          if jumpk > 0 and t == 1 then return "jump" end
          local k = t - jumpk
          if k == 1 then return "right+attack" end
          if k > 1 and k <= 15 then return "attack" .. ((k > 15 - A[3]) and A[2] or "") end
          return ""
        end, function() far() return "" end, { log = false, stop = function(t)
          if not thrown and not lab.p(0).sword then thrown = t end
          if lab.peek(0x55A314, 0, "i32") > s0 then got = t return true end
          if lab.p(0).state == 8 then died = t return true end end })
        row[#row + 1] = ("%s:%s%s"):format(A[1], got and tostring(got) or (died and "D" or "-"), thrown and "" or "!")
      end
      lab.note(("SHOT jump%d x %d y %.0f | %s"):format(jumpk, x, y0, table.concat(row, " ")))
    end
  end
end }
