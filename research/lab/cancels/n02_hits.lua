-- Step 4: being hit during each action tick; trades; press on the dying tick; air catch during each jump tick. ENV=flat
return function(lab)
  local C = lab.include("common"); C.init(lab)
  local A, J, R, L, D, U = 1, 2, 4, 8, 16, 32
  local function rec(i) return lab.peek(i, 0x99, "i8") end
  -- p0 actions (inputs by tick t, p0 faces right)
  local ACT = {
    { "idle", function(t) return 0 end },
    { "guard_up", function(t) return U end },
    { "guard_down", function(t) return D end },
    { "stab_mid", function(t) return t == 1 and A or 0 end },
    { "stab_high", function(t) return U + (t == 1 and A or 0) end },
    { "stab_low", function(t) return D + (t == 1 and A or 0) end },
    { "jump", function(t) return t == 1 and J or 0 end },
    { "jump_fwd", function(t) return R + (t == 1 and J or 0) end },
    { "duck", function(t) return D + (t == 1 and J or 0) end },
    { "walk_fwd", function(t) return R end },
    { "walk_back", function(t) return L end },
    { "forcerun_back", function(t) return L + D + (t == 1 and J or 0) end },
  }
  -- attacker p1 options
  local ATK = {
    { "p1_stab_mid", true, 36, function(s) return function(t) return t == s and A or 0 end end },
    { "p1_stab_high", true, 36, function(s) return function(t) return U + (t == s and A or 0) end end },
    { "p1_stab_low", true, 36, function(s) return function(t) return D + (t == s and A or 0) end end },
  }
  local UATK = {
    { "p1_punch_mid", 14, function(s) return function(t) return t == s and A or 0 end end },
    { "p1_punch_high", 14, function(s) return function(t) return U + (t == s and A or 0) end end },
    { "p1_kick_mid", 28, function(s) return function(t) return t == s and A or 0 end end },
    { "p1_kick_low", 28, function(s) return function(t) return D + (t == s and A or 0) end end },
  }
  local SS = {}
  for s = -8, 26, 2 do SS[#SS + 1] = s end
  local function trial(armed, gap, act, atk, s, n)
    lab.reset()
    lab.place(0, { x = 760, facing = 1, sword = armed })
    lab.place(1, { x = 760 + gap, facing = -1, sword = armed })
    lab.run(20, nil, nil, { log = false })
    local off = 0
    if s < 1 then off = 1 - s end -- attacker starts first: shift p0's action later
    local d0, d1, blk, stun0, stun1, hp0 = nil, nil, nil, nil, nil, lab.peek(0, 0x9A, "i8")
    local st_after = nil
    local hit0
    lab.run(n or 70, function(t) local u = t - off; if u < 1 then return 0 end return act[2](u) end,
      function(t) local u = t - off; return atk(u + 0) end, { log = false, each = function(t)
        local u = t - off
        if not d0 and C.dead(0) then d0 = u end
        if not d1 and C.dead(1) then d1 = u end
        if not blk and (rec(0) ~= 0 or rec(1) ~= 0) then blk = u end
        if not stun0 and C.let(0) == "n" then stun0 = u end
        if not stun1 and C.let(1) == "n" then stun1 = u end
        if not hit0 and lab.peek(0, 0x9A, "i8") < hp0 then hit0 = u end
      end })
    local c
    if d0 and d1 then c = "B" elseif d0 then c = "0" elseif d1 then c = "1"
    elseif stun0 and stun1 then c = "N" elseif stun0 then c = "n" elseif stun1 then c = "m"
    elseif hit0 then c = "h" elseif blk then c = "b" else c = "." end
    local tk = d0 or d1 or stun0 or stun1 or hit0 or blk
    return c, tk
  end
  local function sweep(armed, gap, atkname, atkfn)
    local cols = {}
    for _, s in ipairs(SS) do cols[#cols + 1] = s end
    local rows = {}
    for i = 1, #ACT do rows[#rows + 1] = i end
    local detail = {}
    lab.table(atkname .. (armed and "" or " (unarmed)") .. " gap " .. gap .. ": rows p0 action, cols p1 press tick (p0 action starts tick 1)",
      rows, cols, function(i, s)
        local c, tk = trial(armed, gap, ACT[i], atkfn(s), s)
        if c ~= "." then detail[#detail + 1] = ("%s/s%d:%s@%s"):format(ACT[i][1], s, c, tostring(tk)) end
        return c
      end, { corner = "act\\s" })
    lab.note("HD " .. atkname .. " " .. table.concat(detail, " "))
  end
  lab.note("rows: " .. (function() local t = {} for i, a in ipairs(ACT) do t[#t + 1] = i .. "=" .. a[1] end return table.concat(t, " ") end)())
  lab.note("codes: 0 p0 died, 1 p1 died, B both, n p0 stunned, m p1 stunned, N both stunned, h p0 hurt, b block/recoil, . nothing")
  for _, a in ipairs(ATK) do sweep(true, a[3], a[1], a[4]) end
  for _, a in ipairs(UATK) do sweep(false, a[2], a[1], a[3]) end
  ---------------------------------------------------------------- press on the dying tick
  -- p0 holds up (high guard); p1 low stab kills p0. p0 presses X at death tick + d.
  lab.reset()
  lab.place(0, { x = 760, facing = 1, sword = true }); lab.place(1, { x = 796, facing = -1, sword = true })
  lab.run(20, nil, nil, { log = false })
  local base = lab.save()
  local Dd
  lab.run(40, "up", function(t) return D + (t == 1 and A or 0) end, { log = false, each = function(t) if not Dd and C.dead(0) then Dd = t end end })
  lab.note("dying-tick test: p0 dies on tick " .. tostring(Dd))
  for _, b in ipairs({ { "attack", A }, { "jump", J }, { "down+jump", D + J }, { "attack+jump", A + J } }) do
    local parts = {}
    for d = -6, 2 do
      lab.load(base)
      local d0, d1, path, last = nil, nil, {}, nil
      lab.run(60, function(t) return U + ((t == Dd + d) and b[2] or 0) end, function(t) return D + (t == 1 and A or 0) end,
        { log = false, each = function(t)
          if not d0 and C.dead(0) then d0 = t end
          if not d1 and C.dead(1) then d1 = t end
          local l = C.let(0); if l ~= last then path[#path + 1] = l .. t; last = l end
        end })
      parts[#parts + 1] = ("d%+d:p0dead=%s p1dead=%s %s"):format(d, tostring(d0), tostring(d1), table.concat(path, ">"))
    end
    lab.note("DY " .. b[1] .. " | " .. table.concat(parts, " | "))
  end
  ---------------------------------------------------------------- air catch on each jump tick (unarmed, running jump)
  local parts = {}
  for at = 1, 36, 1 do
    lab.reset()
    lab.place(0, { x = 640, facing = 1, sword = false }); lab.place(1, { x = 560, facing = -1, sword = false })
    lab.run(10, nil, nil, { log = false })
    lab.run(40, "right", nil, { log = false })
    lab.run(at, function(t) return R + (t == 1 and J or 0) end, nil, { log = false })
    local x, y, v = lab.peek(0, 0x24, "f32"), lab.peek(0, 0x28, "f32"), lab.peek(0, 0x34, "f32")
    lab.spawn_sword(x + v, y + 5, -1, 0, 1)
    local got, land, path, last = nil, nil, {}, nil
    lab.run(50, function(t) return R end, nil, { log = false, each = function(t)
      if not got and lab.peek(0, 0x11, "u8") == 0 then got = t end
      local l = C.let(0); if l ~= last then path[#path + 1] = l .. (at + t); last = l end
    end })
    parts[#parts + 1] = ("a%d:%s %s"):format(at, got and ("got+" .. got) or "no", table.concat(path, ">"))
  end
  lab.note("AC " .. table.concat(parts, " | "))
end
