-- Speed: over 300 px from full speed, plain unarmed running beats a slide loop and a hop-kick loop
return function(lab) local D = lab.include("D").init(lab)
  local function go(pol)
    D.setup(620, 1, false, 545, -1, false)
    lab.run(100, "right", nil, { log = false, each = function() local x = lab.peek(0, 0x24, "f32"); if x > 980 then lab.poke(0, 0x24, "f32", x - 352) end end })
    local odo, x0, n = 0, lab.peek(0, 0x24, "f32"), nil
    lab.run(400, function(t) return pol(t) end, nil, { log = false, each = function(t)
      local x = lab.peek(0, 0x24, "f32"); if x > 980 then lab.poke(0, 0x24, "f32", x - 352); odo = odo + 352; x = x - 352 end
      if not n and odo + x - x0 >= 300 then n = t end end, stop = function() return n ~= nil end })
    return n or 999
  end
  local run = go(function() return "right" end)
  local slide = go(function(t) local p = t % 45; if p == 1 then return "right+down+jump" elseif p < 12 then return "down" end return "right" end)
  local kick = go(function(t) return (t % 22 == 1) and "right+attack" or "right" end)
  D.res("t29_nothing_beats_running", run < slide and run < kick, ("300 px: run %d, slide loop %d, kick loop %d ticks"):format(run, slide, kick))
end
