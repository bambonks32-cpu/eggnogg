-- Opening sweep for maps where player 1 starts under player 0's block (maps 2 and 3): run right off the block,
-- turn at t1 and attack at t1+d (tap, low tap, throw = hold 18, down-throw), or attack without turning.
return function(lab)
  local C = lab.include("common")
  local fams = {
    { "turn_tap", function(t1, d) return function(t) if t < t1 then return "right" end if t == t1 + d then return "left+attack" end return "left" end end },
    { "turn_low", function(t1, d) return function(t) if t < t1 then return "right" end if t == t1 + d then return "left+down+attack" end return "left+down" end end },
    { "turn_high", function(t1, d) return function(t) if t < t1 then return "right" end if t == t1 + d then return "left+up+attack" end return "left+up" end end },
    { "turn_throw", function(t1, d) return function(t) if t < t1 then return "right" end if t >= t1 + d and t < t1 + d + 18 then return "left+attack" end return "left" end end },
    { "fwd_throwd", function(t1, d) return function(t) if t >= t1 and t < t1 + 18 then return "right+attack" .. (t >= t1 + 13 and "+down" or "") end return "right" end end },
    { "stop_stabd", function(t1, d) return function(t) if t < t1 then return "right" end if t == t1 + d then return "down+attack" end return "" end end },
  }
  for _, cpu in ipairs({ false, true }) do
    local best = {}
    for _, f in ipairs(fams) do
      local fb
      for t1 = 4, 64, 4 do
        local row = {}
        for d = 0, 24, 4 do
          C.start(lab, { cpu = cpu })
          local pol = f[2](t1, d)
          local kill, die
          lab.run(200, pol, nil, { log = false, stop = function(t)
            if not kill and lab.p(1).state == 8 then kill = t end
            if not die and lab.p(0).state == 8 then die = t end
            return kill or die end })
          row[#row + 1] = kill and ("K" .. kill) or (die and ("D" .. die) or "-")
          if kill and (not fb or kill < fb[1]) then fb = { kill, t1, d } end
        end
        lab.note(("OPEN %s %s t1 %d | d0..24: %s"):format(cpu and "cpu" or "idle", f[1], t1, table.concat(row, " ")))
      end
      lab.note(("BESTOPEN %s %s %s"):format(cpu and "cpu" or "idle", f[1], fb and ("kill %d at t1 %d d %d"):format(fb[1], fb[2], fb[3]) or "none"))
    end
  end
end
