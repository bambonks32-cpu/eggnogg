return function(lab)
  local C = lab.include("common")
  local F = C.F
  C.reset(lab)
  local MX = 904
  local function fuse_present() for _, th in ipairs(lab.things()) do if th.type == 4 then return true end end return false end
  lab.place(0, { x = MX + 80, sword = false, facing = -1 }); lab.place(1, { x = 560, sword = true, facing = 1 }); C.q(lab, 12)
  local b = C.spawn(lab, MX, 140, 0, 0, 0)
  local had = false
  lab.run(400, nil, nil, { log = false, stop = function(t, lab) local f = fuse_present(); if had and not f then return true end; had = f end })
  local SB = lab.save()
  -- sword trajectory after blast
  local tr = {}
  lab.run(200, nil, nil, { log = false, each = function(t, lab) local s = C.sread(lab, b); if t % 5 == 0 or t < 6 then tr[#tr+1] = F("%d:%.0f/%.1f", t, s.y, s.vy) end end })
  lab.note("sword after blast: " .. table.concat(tr, " "))
  for _, k in ipairs({ 135, 140, 145 }) do
    lab.load(SB)
    lab.place(0, { x = MX + 24, y = 143.85, sword = false, facing = -1 })
    local tr = {}
    lab.run(180, function(t) if t == k then return "jump+left" end if t > k and t < k + 40 then return "left" end return "" end, nil, { log = false, each = function(t, lab)
      local p = lab.p(0); local s = C.sread(lab, b)
      if t >= 155 and t <= 172 then tr[#tr+1] = F("%d:p(%.1f,%.1f %s) s(%.1f,%.1f)", t, p.x, p.y, C.sname(lab,0), s.x, s.y) end
    end })
    lab.note("k" .. k .. ": " .. table.concat(tr, " "))
  end
end
