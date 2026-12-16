-- Turnaround slide: turn ticks 1-3 slide (old direction), 4-14 duck, 15+ slide in the new direction
return function(lab) local D = lab.include("D").init(lab)
  local out = {}
  for _, k in ipairs({ 2, 8, 16 }) do
    D.setup(600, 1, true, 1040, -1, true)
    lab.run(40, "right", nil, { log = false })
    local r = D.rec(k + 2, function(t) if t < k then return "left" end if t == k then return "left+down+jump" end return "left+down" end)
    out[k] = (r[k].l == "d" and r[k].sub == 1) and "slide" or (r[k].l == "d" and "duck" or r[k].l)
  end
  D.res("t07_turnaround_slide", out[2] == "slide" and out[8] == "duck" and out[16] == "slide", ("turn2=%s turn8=%s turn16=%s"):format(out[2], out[8], out[16]))
end
