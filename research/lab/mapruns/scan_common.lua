-- m00 scan: map rules, a private tile dump, the CPU switch test.
return function(lab, sel)
  local C = lab.include("common")
  C.start(lab, {})
  local R = C.rules(lab)
  lab.note(("RULES sel=%d name=%s W=%d H=%d roomdefs=%d rooms=%d karate=%d gofix=%d roundany=%d target=%d armedlim=%d active=%d")
    :format(sel, R.name, R.W, R.H, R.roomdefs, math.floor(R.W / 528), R.karate, R.gofix, R.roundany, R.target, R.armedlim, lab.active_room()))
  local p0, p1 = lab.p(0), lab.p(1)
  lab.note(("PLAYERS p0 %.2f,%.2f sw%d  p1 %.2f,%.2f sw%d"):format(p0.x, p0.y, p0.sword and 1 or 0, p1.x, p1.y, p1.sword and 1 or 0))
  for _, t in ipairs(lab.things()) do lab.note(("THING s%d ty%d %.1f,%.1f st%d"):format(t.slot, t.type, t.x, t.y, t.state)) end
  -- private dump
  local f = io.open(C.PRIV .. "map" .. sel .. ".grid", "w")
  local ffi = lab.ffi
  local mct = ffi.cast("uint8_t* (__cdecl *)(float, float)", 0x434B30)
  local ids = {}
  for row = 0, math.floor(R.H / 16) - 1 do
    local line = {}
    for col = 0, math.floor(R.W / 16) - 1 do
      local p = mct(col * 16 + 8, row * 16 + 8)
      local ch = "?"
      if p ~= nil then
        local id, arg = p[0], p[2]
        local solid, deadly = C.tinfo(lab, id)
        ids[id] = (ids[id] or 0) + 1
        if id == 5 then ch = (p[1] == 2) and "v" or "X"
        elseif id == 6 then ch = "M"
        elseif id == 9 or id == 10 then ch = "E"
        elseif id == 0x1E then ch = tostring(arg)
        elseif id == 0x1C then ch = (arg == 2) and "*" or (arg == 3 and "K" or "T")
        elseif deadly ~= 0 then ch = "W"
        elseif solid ~= 0 then ch = "#"
        else ch = "." end
      end
      line[#line + 1] = ch
      if col % 33 == 32 then line[#line + 1] = "|" end
    end
    if f then f:write(("%02d %s\n"):format(row, table.concat(line))) end
  end
  if f then f:close() lab.note("private dump written") else lab.note("PRIVATE DUMP FAILED") end
  local l = {}
  for k, v in pairs(ids) do l[#l + 1] = k .. "=" .. v end
  lab.note("ids " .. table.concat(l, " "))
  -- tick-1 alignment: hold right from tick 1
  C.start(lab, {})
  local x0 = lab.p(0).x
  local first
  lab.run(10, "right", nil, { log = false, each = function(t) if not first and lab.p(0).x ~= x0 then first = t end end })
  lab.note(("ALIGN right held from tick 1: x first changes on tick %s; countdown now %d"):format(tostring(first), lab.countdown()))
  -- CPU test: P0 walks in with a high guard, then low
  for _, cpu in ipairs({ false, true }) do
    C.start(lab, { cpu = cpu })
    local s = {}
    lab.run(120, function(t) if t < 60 then return "right+up" else return "right+down" end end, nil, { log = false,
      each = function(t)
        if t % 10 == 0 then
          local q = lab.p(1)
          s[#s + 1] = ("%d:%02x/%d/%d"):format(t, q.cmd, q.state, q.sprite)
        end
      end })
    lab.note(("CPU=%s p1 cmd/state/sprite: %s  p0 dead=%s p1 dead=%s"):format(tostring(cpu), table.concat(s, " "),
      tostring(lab.p(0).dead), tostring(lab.p(1).dead)))
  end
end
