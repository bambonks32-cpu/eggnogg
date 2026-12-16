-- ENV=flat: matrices after a head bounce (p0 lands on p1's head) and after being squashed; armed and unarmed
return function(lab)
  local C = lab.include("common"); C.init(lab)
  for _, armed in ipairs({ true, false }) do
    local tag = armed and "" or "U_"
    local function setup()
      C.place2(760, 1, armed, 900, -1, armed)
      lab.place(1, { x = 760, y = 143.85 })
      lab.place(0, { x = 762, y = 110, vy = 1 })
    end
    setup()
    local path, last = {}, nil
    lab.run(60, nil, nil, { log = false, each = function(t)
      local l = C.let(0) .. lab.peek(0, 0x88, "u8"); if l ~= last then path[#path + 1] = l .. "@" .. t .. ("(vy%.2f)"):format(lab.peek(0, 0x38, "f32")); last = l end end })
    lab.note("BOUNCE " .. tag .. table.concat(path, " "))
    C.S(tag .. "headbounce", 45, setup)
  end
end
