return function(L) lab = L
  N("base: %s || %s", ps(0), ps(1))
  -- full trace punch close
  for _, g in ipairs({14, 30}) do
    lab.reset(); put(0, 760, 1); put(1, 760+g, -1); lab.run(5, nil, nil, {log=false})
    lab.section("trace gap " .. g)
    N("TRACE gap %d start: %s || %s", g, ps(0), ps(1))
    lab.run(50, {{1,1,"attack"}}, nil, {each=function(t) trace(t) end})
  end
  -- gap sweep front / behind
  for _, beh in ipairs({false, true}) do
    for g = 12, 50, 2 do
      lab.reset(); put(0, 760, 1); put(1, 760+g, beh and 1 or -1); lab.run(5, nil, nil, {log=false})
      local r = measure(60, {{1,1,"attack"}}, nil)
      N("SWEEP behind=%s gap=%d %s", tostring(beh), g, rs(r))
    end
  end
end
