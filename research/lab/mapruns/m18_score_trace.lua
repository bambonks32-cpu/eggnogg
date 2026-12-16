-- Map 4: trace what a thrown sword does, and whether anything scores.
return { map = 4, settle_ticks = 0, run = function(lab)
  local C = lab.include("common"); local B = lab.include("bot")
  local function thr(w, aim, a)
    return function(t)
      if t <= w then return "right" end
      if t == w + 1 then return "right+attack" end
      if t <= w + 15 then return "attack" .. ((t > w + 15 - a) and aim or "") end
      return "" end
  end
  local function trial(name, setup, pol, n)
    C.start(lab, {}); lab.kill(1)
    if setup then setup() end
    lab.note("TRIAL " .. name)
    lab.run(n or 200, pol, function() B.park(lab) return "" end, { events = true, things = true, log = false })
    lab.note(("TRIAL %s score %d"):format(name, lab.peek(0x55A314, 0, "i32")))
  end
  trial("start U3", nil, thr(0, "+up", 3), 160)
  trial("air x440 y40 D5", function() lab.place(0, { x = 440, y = 40, vx = 0, vy = 0 }) end, thr(0, "+down", 5), 120)
  trial("fall x496 y40 armed", function() lab.place(0, { x = 496, y = 40, vx = 0, vy = 0 }) end, function() return "" end, 80)
  trial("air x470 y30 N", function() lab.place(0, { x = 470, y = 30, vx = 0, vy = 0 }) end, thr(0, "", 0), 120)
end }
