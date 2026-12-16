-- ENV=hazards: matrix over a mine launch (p0 stands on the mine until it blows)
return function(lab)
  local C = lab.include("common"); C.init(lab)
  local mx = lab.spots.mine.on.x
  lab.note("mine on x=" .. tostring(mx))
  for _, armed in ipairs({ true, false }) do
    local tag = armed and "" or "U_"
    local function pre()
      lab.reset()
      lab.place(0, { x = mx, facing = 1, sword = armed }); lab.place(1, { x = 560, facing = 1, sword = true })
    end
    pre()
    local B
    local path, last = {}, nil
    lab.run(150, function(t) return t == 37 and "jump" or nil end, nil, { log = false, each = function(t)
      local l = C.let(0); if l ~= last then path[#path + 1] = l .. t .. ("(vy%.2f vx%.2f)"):format(lab.peek(0, 0x38, "f32"), lab.peek(0, 0x34, "f32")); last = l end
      if not B and lab.peek(0, 0x38, "f32") < -3 then B = t end end })
    lab.note(("MINE %s blast/launch tick %s path %s"):format(tag, tostring(B), table.concat(path, " ")))
    if B then
      C.S(tag .. "mine_launch", 60, function() pre(); lab.run(B - 4, function(t) return t == 37 and "jump" or nil end, nil, { log = false }) end, nil, nil, { post = 50 })
    end
  end
end
