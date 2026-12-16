-- b5: single push action on a fresh spawn standing e px from a pit edge (arena, behind-rule spawn at x=968, leader L=1000)
return function(lab)
  local C = lab.include("common")
  local P = lab.include("pushlib")
  local function build(pb)
    C.rbox(1, 0, 32, 2, 8, 20)
    for c = 0, 32 do C.rt(1, c, 9, 2) end
    if pb then C.rbox(1, pb - 4, pb, 9, 11, 20) end
  end
  local VINS = {
    { "none", nil }, { "toward", "right" }, { "away", "left" }, { "hop", "up" },
    { "atk7", function(t) if t == 8 then return "attack" end end },
    { "gup", function(t) if t > 1 then return "up" end end }, { "gdown", function(t) if t > 1 then return "down" end end },
    { "jump7", function(t) if t >= 7 and t <= 9 then return "jump" end end },
    { "holdatk", "attack" },
  }
  local ACTS = { "stab", "highstab", "lowstab", "walk", "slide", "fleche" }
  for _, armed in ipairs({ true, false }) do
  for _, pb in ipairs({ 26, 25, 24 }) do
    local e = 968 - (528 + 16 * (pb + 1))
    lab.section(("pit edge e=%d px, leader armed=%s"):format(e, tostring(armed)))
    for _, act in ipairs(armed and ACTS or { "punch", "kick", "walk", "slide" }) do
      for _, vin in ipairs(VINS) do
        local cells = {}
        for k = 0, 16, 2 do
          local r = P.trial(lab, C, { leader = 0, L = 1000, Ly = 143.85, armed = armed, seed = 1234567, vx0 = 700, vy0 = 143.85,
            build = function() build(pb) end, lin = P.once(lab, 0, 1, 40, act, k, 26), vin = vin[2], T = 110 })
          local c = "."
          if r.vdeath then c = r.vdeath.y > 150 and "P" or "S" end
          if r.ldeath then
            if r.vdeath and r.ldeath.t > r.vdeath.t then c = c .. "x" else c = c .. "X" end
          end
          cells[#cells + 1] = ("%-3s"):format(c)
          if k == 0 and vin[1] == "none" then lab.note(("  %s k0 victim x range %.1f..%.1f"):format(act, r.minx, r.maxx)) end
        end
        lab.note(("%-8s v=%-7s %s"):format(act, vin[1], table.concat(cells, "")))
      end
    end
  end
  end
end
