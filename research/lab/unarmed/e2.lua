return function(L) lab = L
  -- aim dynamics
  lab.reset(); put(0, 760, 1); put(1, 790, -1); lab.run(12, nil, nil, {log=false})
  local s = ""
  lab.run(30, {{1,15,"up"},{16,30,"down"}}, nil, {log=false, each=function(t)
    s = s .. fmt(" %d:%.1f/%.1f", t, F(0,0xc0,"f32"), F(0,0x58,"f32")) end})
  N("AIM up1-15 down16-30 (c0/shoulderY):%s", s)
  local dirs = {"", "up", "down"}
  for _, g in ipairs({16, 28}) do
   for _, ad in ipairs(dirs) do
    for _, vd in ipairs(dirs) do
      for _, pre in ipairs({0, 8}) do
      lab.reset(); put(0, 760, 1); put(1, 760+g, -1); lab.run(12, nil, nil, {log=false})
      -- both hold their direction for pre ticks, then attacker taps attack (still holding)
      local hold0 = ad
      local in0 = {{1, pre+40, hold0}, {pre+1, pre+1, "attack"}}
      local in1 = (vd ~= "") and vd or nil
      local r = measure(pre+40, in0, in1)
      N("HEIGHT gap=%d att=%s vic=%s pre=%d -> %s", g, ad=="" and "mid" or ad, vd=="" and "mid" or vd, pre, rs(r))
      end
    end
   end
  end
end
