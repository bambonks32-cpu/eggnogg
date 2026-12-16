-- Map 1 (karate, both unarmed, 64 px apart): fastest opening kill vs idle and vs CPU.
return { map = 1, settle_ticks = 0, run = function(lab)
  local C = lab.include("common")
  local fams = {
    { "punch", function(k) return function(t) if t == k then return "right+attack" end return "right" end end },
    { "punchhold", function(k) return function(t) if t >= k and t < k + 20 then return "right+attack" end return "right" end end },
    { "punchup", function(k) return function(t) if t == k then return "right+up+attack" end return "right" end end },
    { "punchdown", function(k) return function(t) if t == k then return "right+down+attack" end return "right" end end },
    { "jumpkick", function(k) return function(t) if t == 1 then return "right+jump" end if t == k then return "right+attack" end return "right" end end },
    { "jumpkickd", function(k) return function(t) if t == 1 then return "right+jump" end if t == k then return "right+down+attack" end return "right" end end },
    { "slidekick", function(k) return function(t) if t == 1 then return "right+down+jump" end if t < k then return "right+down" end if t == k then return "right+down+attack" end return "right" end end },
    { "lateJump", function(k) return function(t) if t == k then return "right+jump" end if t == k + 6 then return "right+attack" end return "right" end end },
  }
  for _, cpu in ipairs({ false, true }) do
    for _, f in ipairs(fams) do
      local row = {}
      for k = 1, 30 do
        C.start(lab, { cpu = cpu })
        local pol = f[2](k)
        local kill, die
        lab.run(150, function(t) return pol(t) end, nil, { log = false, stop = function(t)
          if not kill and lab.p(1).state == 8 then kill = t end
          if not die and lab.p(0).state == 8 then die = t end
          return kill or die end })
        row[#row + 1] = ("%d:%s"):format(k, kill and ("K" .. kill) or (die and ("D" .. die) or "-"))
      end
      lab.note(("OPEN1 %s %s | %s"):format(cpu and "cpu" or "idle", f[1], table.concat(row, " ")))
    end
  end
end }
