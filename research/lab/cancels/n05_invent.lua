-- Step 6: invented probes. ENV=ledges (pit5 edge x=720; open floor right of it).
return function(lab)
  local C = lab.include("common"); C.init(lab)
  local A, J, R, L, D, U = 1, 2, 4, 8, 16, 32
  local bit = require("bit")
  local LEDGE = lab.env and lab.env.name == "ledges"
  local function jb() return lab.peek(0, 0xA0, "u8") end
  local function ab() return lab.peek(0, 0xA1, "u8") end
  ---------------------------------------------------------------- 1. head bounce keeps a jump buffer
  if not LEDGE then for _, armed in ipairs({ true, false }) do
    local function setup()
      lab.reset()
      lab.place(0, { x = 900, facing = 1, sword = armed }); lab.place(1, { x = 1000, facing = -1, sword = armed })
      lab.run(20, nil, nil, { log = false })
      lab.place(1, { x = 1000, y = 143.85 })
      lab.place(0, { x = 1002, y = 110, vy = 1 })
    end
    -- find bounce tick: vy goes negative
    setup()
    local Bt
    lab.run(20, nil, nil, { log = false, each = function(t) if not Bt and lab.peek(0, 0x38, "f32") < -1 then Bt = t end end })
    local parts = {}
    for k = -8, 3 do
      for _, btn in ipairs({ J, A, D + J }) do
        setup()
        local path, last, land, trace = {}, nil, nil, {}
        lab.run(70, function(t) return (t == Bt + k) and btn or 0 end, nil, { log = false, each = function(t)
          local l = C.let(0); if l ~= last then path[#path + 1] = l .. t; last = l end
          if t >= Bt - 2 and t <= Bt + 3 then trace[#trace + 1] = ("%d:jb%d,ab%d,vy%.2f"):format(t, jb(), ab(), lab.peek(0, 0x38, "f32")) end
        end })
        parts[#parts + 1] = ("k%+d %s: %s"):format(k, btn == J and "J" or (btn == A and "A" or "DJ"), table.concat(path, ">"))
        if k == -2 and btn == J then lab.note("BT trace " .. table.concat(trace, " ")) end
      end
    end
    lab.note(("BB %s bounce tick %s | %s"):format(armed and "armed" or "unarmed", tostring(Bt), table.concat(parts, " | ")))
  end
  end
  ---------------------------------------------------------------- 2. fall attack lock
  -- 2. fall attack lock: walk off, press on fall tick k
  if LEDGE then
  for _, armed in ipairs({ true, false }) do
    for _, how in ipairs({ "walk", "run", "slide", "jump" }) do
      local parts = {}
      for k = 0, 9 do
        lab.reset()
        lab.place(0, { x = 800, facing = -1, sword = armed }); lab.place(1, { x = 1000, facing = -1, sword = true })
        lab.run(10, nil, nil, { log = false })
        local F0 = nil
        local inp
        if how == "walk" then inp = function(t) return "left" end
        elseif how == "run" then inp = function(t) return "left" end
        elseif how == "slide" then inp = function(t) if t < 30 then return "left" end if t == 30 then return "left+down+jump" end return "down" end
        else inp = function(t) if t < 25 then return "left" end if t == 25 then return "left+jump" end return "left" end end
        if how == "walk" then lab.place(0, { x = 735, facing = -1 }); lab.run(3, nil, nil, { log = false }) end
        local t0 = 0
        local path, last, fired = {}, nil, nil
        lab.run(120, function(t)
            local m = inp(t)
            if F0 and t == F0 + k then m = m .. "+attack" end
            return m
          end, nil, { log = false, each = function(t)
            local g = bit.band(lab.peek(0, 0x0C, "u8"), 1)
            local onground = lab.p(0).grounded
            if not F0 and how ~= "jump" and not onground and t > 2 then F0 = t end
            if not F0 and how == "jump" and t == 25 then F0 = 25 end
            local l = C.let(0); if l ~= last then path[#path + 1] = l .. (F0 and ("@" .. (t - F0)) or ("t" .. t)); last = l end
          end })
        parts[#parts + 1] = ("k%d:%s"):format(k, table.concat(path, ">"))
      end
      lab.note(("FL %s %s | %s"):format(armed and "A" or "U", how, table.concat(parts, " | ")))
    end
  end
  end
  if LEDGE then return end
  ---------------------------------------------------------------- 3. hit during recoil after a blocked stab
  for _, s in ipairs({ 4, 8, 12, 16, 20 }) do
    lab.reset()
    lab.place(0, { x = 800, facing = 1, sword = true }); lab.place(1, { x = 836, facing = -1, sword = true })
    lab.run(20, nil, nil, { log = false })
    local ev = {}
    local prev = ""
    lab.run(60, function(t) return t == 1 and "attack" or nil end, function(t) return (t == s) and "up+attack" or "up" end,
      { log = false, each = function(t)
        local str = ("%s/%s sw%d,%d hp%d,%d r%d,%d"):format(C.let(0), C.let(1), 1 - lab.peek(0, 0x11, "u8"), 1 - lab.peek(1, 0x11, "u8"),
          lab.peek(0, 0x9A, "i8"), lab.peek(1, 0x9A, "i8"), lab.peek(0, 0x99, "i8"), lab.peek(1, 0x99, "i8"))
        if str ~= prev then ev[#ev + 1] = t .. ":" .. str; prev = str end
      end })
    lab.note(("RC p1 high stab at %d after p0 mid stab blocked | %s"):format(s, table.concat(ev, " ")))
  end
  ---------------------------------------------------------------- 4. two buffers at once during the stab lock and the duck lock
  local function twobuf(name, pre, n_lock, first_ok)
    local rows = {}
    for t1 = first_ok, n_lock do
      local row = {}
      for t2 = first_ok, n_lock do
        lab.reset()
        lab.place(0, { x = 800, facing = 1, sword = true }); lab.place(1, { x = 1000, facing = -1, sword = true })
        lab.run(20, nil, nil, { log = false })
        local path, last = {}, nil
        lab.run(n_lock + 50, function(t)
            local m = pre(t)
            if t == t1 then m = bit.bor(m, J) end
            if t == t2 then m = bit.bor(m, A) end
            return m
          end, nil, { log = false, each = function(t)
            local l = C.let(0); if l ~= last and t > 1 then path[#path + 1] = l .. t; last = l end end })
        row[#row + 1] = table.concat(path, ">"):sub(1, 22)
      end
      rows[#rows + 1] = ("j%d: "):format(t1) .. table.concat(row, " | ")
    end
    lab.note("TB " .. name .. " cols attack tick " .. first_ok .. ".." .. n_lock)
    for _, r in ipairs(rows) do lab.note("TB " .. name .. " " .. r) end
  end
  twobuf("stab", function(t) return t == 1 and A or 0 end, 24, 15)
  twobuf("duck", function(t) return D + (t == 1 and J or 0) end, 16, 7)
end
