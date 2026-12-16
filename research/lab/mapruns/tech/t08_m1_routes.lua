-- Map 1 (karate) full routes, seed R: vs idle 920 (punch 25, centre jumps 58/96/130), vs CPU 946 (push kill, no punch).
return { map = 1, settle_ticks = 0, run = function(lab)
  local D = lab.include("demo")
  local routes = {
    { "m1_vs_idle", "idle", 920, "open_m1idle@1 jj22@210 slidec@281 jj26@347 fleche@437 jj18@567 jj22@672 jj26@758" },
    { "m1_vs_cpu", "cpu", 946, "open_m1cpu@3 jj22@206 throw@315 jj26@403 jump@481 jj22@616 jj26@716 jj22@793" },
  }
  for _, r in ipairs(routes) do
    local t = D.route(lab, r[2], false, r[4])
    D.result(lab, r[1], t == r[3], t, "end " .. tostring(t) .. " expected " .. r[3])
  end
end }
