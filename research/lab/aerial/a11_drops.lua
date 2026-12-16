-- a11: (A) does fall height / fall speed change a head bounce, kick or stab? (B) ledge drops onto a
-- grounded opponent: platform 2/4/8 tiles high, leave by walking, running or jumping; attack at k.
-- map: maps/blank24 (runtime tiles)
return function(lab)
  local G, C, A = lab.include("common3").setup(lab)
  local FY = G.FY

  ------------------------------------------------------------------ A: fall height probe
  lab.section("A fall height")
  local HS = { 14, 20, 24, 32, 48, 64, 96, 128, 160 }
  local modes = {
    { "una-none", false, nil }, { "una-kick", false, "kick" }, { "arm-none", true, nil }, { "arm-fleche", true, "fleche" },
  }
  for _, vic in ipairs({ "una", "mid", "hi", "duck" }) do
    for _, m in ipairs(modes) do
      for _, dx in ipairs({ 0, 6 }) do
        for _, hh in ipairs(HS) do
          lab.reset()
          local pre1, in1 = A.def(vic)
          lab.place(1, { x = 800, facing = -1, sword = vic ~= "una" })
          lab.place(0, { x = 900, facing = -1, sword = m[2] })
          G.run(30, nil, pre1)
          lab.place(0, { x = 800 - dx, y = FY - hh, vx = 0, vy = 0, facing = 1, sword = m[2] })
          local pressed, vpre, vb, tb, top, sq, land = nil, nil, nil, nil, nil, 0, nil
          local stun = 0
          local lastvy = 0
          local c, info = G.trial(140, function(t)
            local p = lab.p(0)
            local s = ""
            if m[3] and not pressed and p.y >= FY - 38 and t > 1 then pressed = t; s = "attack" end
            if m[3] == "fleche" and not pressed and t == 1 then end
            return s
          end, in1, { each = function(t)
            local p = lab.p(0)
            if not vb and lastvy > 0 and p.vy < 0 then vb = p.vy; vpre = lastvy; tb = t end
            if vb and not land then top = math.min(top or 1e9, p.y) end
            if tb and not land and p.grounded and t > tb then land = t end
            lastvy = p.vy
            if G.squashed(1) then sq = sq + 1 end
            if C.st(1) == "stun" then stun = stun + 1 end
          end, stop = function(t) return t > 100 and lab.p(0).grounded end })
          local rise = (vb and top) and (lab.p(1).y - top) or 0
          lab.note(("A vic=%s mode=%s dx=%d h=%d: %s vin=%s vout=%s bounce_top_above_vfeet=%.1f sq=%d stun=%d hp1=%d press=%s"):format(
            vic, m[1], dx, hh, c, vpre and ("%.2f"):format(vpre) or "-", vb and ("%.3f"):format(vb) or "-", rise, sq, stun,
            C.hp(1), tostring(pressed)))
        end
      end
    end
  end

  ------------------------------------------------------------------ B: ledge drops
  local EDGE = 784 -- platform columns 0..15 -> right edge x = 784
  local DXS = lab.range(0, 96, 8)
  local KS = lab.range(1, 45, 4)
  local function drop_table(H, how, atk, vic)
    lab.table(("B drop H=%d how=%s atk=%s vic=%s (rows dx=p1.x-edge, cols k after leaving)"):format(H, how, atk, vic), DXS, KS,
      function(dx, k)
        lab.reset()
        G.plat(0, 15, H)
        local pre1, in1 = A.def(vic)
        local armed = atk ~= "kick"
        local sx = ({ walk = 772, run = 680, jump = 778, coyote = 680 })[how]
        lab.place(0, { x = sx, from_y = 352 - 16 * H - 20, facing = 1, sword = armed })
        lab.place(1, { x = EDGE + dx, facing = -1, sword = vic ~= "una" })
        G.run(20, nil, pre1)
        local L, landed
        local c = G.trial(170, function(t)
          local p = lab.p(0)
          if not L and not p.grounded then L = t end
          if L and not landed and p.grounded and t > L + 2 then landed = t end
          local s = ""
          if not landed then s = "right" end
          if how == "jump" and t == 1 then s = s .. "+jump" end
          if how == "coyote" and L and t == L + 3 then s = s .. "+jump" end
          local rel = L and (t - L + 1) or -99
          if how == "jump" then rel = t end
          if atk == "fleche" or atk == "kick" then if rel == k then s = s .. "+attack" end
          elseif atk == "flup" then if rel == k then s = s .. "+attack+up" end
          elseif atk == "fldn" then if rel == k then s = s .. "+attack+down" end
          elseif atk == "throw" then if rel >= k and rel < k + 16 then s = s .. "+attack" end end
          return s
        end, in1, { stop = function(t) return landed and t > landed + 30 end })
        return c
      end, { corner = "dx" })
  end
  for _, H in ipairs({ 2, 4, 8 }) do
    for _, how in ipairs({ "walk", "run", "jump" }) do
      for _, atk in ipairs({ "none", "fleche", "kick", "throw" }) do
        for _, vic in ipairs({ "mid", "hi", "lo", "una" }) do drop_table(H, how, atk, vic) end
      end
    end
  end
  for _, atk in ipairs({ "flup", "fldn" }) do for _, vic in ipairs({ "mid", "hi", "lo" }) do drop_table(4, "walk", atk, vic) end end
  for _, atk in ipairs({ "none", "fleche", "kick" }) do for _, vic in ipairs({ "mid", "hi", "una" }) do drop_table(4, "coyote", atk, vic) end end
end
