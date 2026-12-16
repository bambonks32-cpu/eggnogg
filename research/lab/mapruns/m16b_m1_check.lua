return { map = 1, settle_ticks = 0, run = function(lab)
  lab.include("route_check")(lab, {
    { "m1-idle", "idle", false, "open_m1idle@1 jj22@210 slidec@281 jj26@347 fleche@437 jj18@567 jj22@672 jj26@758" },
    { "m1-cpu", "cpu", false, "open_m1cpu@3 jj22@206 throw@315 jj26@403 jump@481 jj22@616 jj26@716 jj22@793" },
  }, { seeds = 30, win = 2 })
end }
