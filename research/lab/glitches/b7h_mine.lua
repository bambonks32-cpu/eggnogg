-- b7h (ENV=hazards): mine with a full thing pool
return function(lab)
  local C = lab.include("common")
  local n = lab.note
  local function desc()
    local l = {}
    for _, t in ipairs(lab.things()) do l[#l + 1] = ("s%d:t%d"):format(t.slot, t.type) end
    return ("used=%d [%s]"):format(C.slots(lab), table.concat(l, " "))
  end
  n("spots: mine " .. tostring(lab.spots.mine and lab.spots.mine.x) .. " base " .. desc())
  for _, k in ipairs({ 0, 10, 11, 12, 13 }) do
    lab.section("mine with " .. k .. " swords")
    lab.reset()
    lab.place(0, { x = 620, facing = -1, sword = false }); lab.place(1, { x = 1000, facing = -1, sword = false })
    lab.run(3, nil, nil, { log = false })
    for i = 1, k do lab.spawn_sword(744 + 14 * i, 120, 0, 0, 0) end
    lab.run(20, nil, nil, { log = false })
    n("before " .. desc())
    local fuse, died
    lab.run(200, function(t) if t < 30 then return "left" end end, nil, { log = false, events = "quiet", each = function(t, L)
      for _, th in ipairs(L.things()) do if th.type == 4 and not fuse then fuse = t end end
      if L.p(0).dead and not died then died = t end end })
    n(("k=%d: fuse thing first seen t%s, p0 died t%s, p0 at %.1f,%.1f | %s"):format(k, tostring(fuse), tostring(died), lab.p(0).x, lab.p(0).y, desc()))
    for _, e in ipairs(lab.last_events or {}) do if type(e) == "string" and (e:find("thing") or e:find("p0 st")) then n("  E " .. e) end end
  end
end
