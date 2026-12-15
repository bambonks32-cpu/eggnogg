-- Wall return (catch your own rebound): wall 70 px ahead (map box), neutral throw, jump straight up on press+35:
-- re-armed in the air (c2 S: jump band press+32..39).
return function(lab)
  local K = lab.include("tk")
  K.setup(lab, 970, 560, true); lab.place(1, { x = 560, facing = 1 }); lab.run(3, nil, nil, { log = false })
  local s = K.throw(2); s[#s + 1] = { 37, 37, "jump" }
  local _, d0 = K.go(lab, 80, s)
  return K.report(lab, "wall_return", lab.p(0).sword and not d0, "armed " .. tostring(lab.p(0).sword) .. ", died " .. tostring(d0))
end
