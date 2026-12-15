local START = 540
for _, sw in ipairs({false, true}) do
  local tag = sw and "ARMED" or "UNARMED"
  sec("time to distance " .. tag)
  setup(START, sw)
  local g, r, s = reach(400, "right"); note(tag .. " run: " .. s)
  setup(START, sw)
  g, r, s = reach(400, function(t) return t % 2 == 1 and "right+jump" or "right" end)
  note(tag .. " hop from start: " .. s)
  local hops = {}
  for t = 2, #r do if r[t].st == "jump" and r[t-1].st ~= "jump" then hops[#hops+1] = t end end
  note(tag .. " hop takeoff ticks: " .. table.concat(hops, ","))
  for _, k in ipairs({10, 20, 30, 40, 60}) do
    setup(START, sw)
    g, r, s = reach(400, function(t) if t <= k then return "right" end return (t % 2 == 1) and "right+jump" or "right" end)
    note(tag .. (" run %d then hop: "):format(k) .. s)
  end
  for _, k in ipairs({5, 6, 8, 10, 15, 20, 30, 40, 60, 80}) do
    setup(START, sw)
    g, r, s = reach(400, function(t) if t <= k then return "right" elseif t == k+1 then return "right+down+jump" end return "right+down" end)
    local stx = {}
    note(tag .. (" run %d then slide(hold down+right): "):format(k) .. s .. "  states@k+1..k+3 " .. r[k+1].st .. "," .. r[k+2].st .. " vx " .. f3(r[k+1].vx) .. " sp" .. r[k+1].sprite)
  end
end
sec("slide trace unarmed run 40 then slide, hold down only")
setup(START, false)
local r = trace(200, function(t) if t <= 40 then return "right" elseif t == 41 then return "down+jump" end return "down" end)
dump(r, 38, 140)
sec("slide trace then release down at various ticks")
for _, rel in ipairs({10, 15, 16, 20, 30}) do
  setup(START, false)
  r = trace(80, function(t) if t <= 40 then return "right" elseif t == 41 then return "down+jump" elseif t < 41 + rel then return "down" end return "" end)
  local seq = {}
  for t = 41, 41 + rel + 6 do seq[#seq+1] = r[t].st .. "/" .. r[t].sprite .. "/" .. f2(r[t].vx) end
  note("release after " .. rel .. ": " .. table.concat(seq, " "))
end
sec("slide then jump press")
for _, jt in ipairs({2, 5, 10, 14, 15, 16, 17, 20}) do
  setup(START, false)
  r = trace(60, function(t) if t <= 40 then return "right" elseif t == 41 then return "down+jump" elseif t == 41 + jt then return "down+jump+right" end return "down+right" end)
  local seq = {}
  for t = 41 + jt - 1, 41 + jt + 6 do seq[#seq+1] = r[t].st .. "/" .. r[t].sprite .. "/" .. f2(r[t].vx) .. "/" .. f2(r[t].vy) end
  note("slide jump at +" .. jt .. ": " .. table.concat(seq, " "))
end
sec("duck walk and crawl")
setup(700, false)
r = trace(60, {{1, 60, "down"}, {8, 8, "jump"}, {30, 60, "right"}})
dump(r, 6, 40)
