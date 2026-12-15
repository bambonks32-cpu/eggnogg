return function(lab)
  local C = lab.include("common"); C.init(lab)
  local t0 = os.clock()
  C.matrix{ name = "jump", N = 40, setup = function() C.place2(700, 1, true, 1040, -1, true) end,
    base = function(t) return t == 1 and 2 or 0 end }
  lab.note(("time %.2f s"):format(os.clock() - t0))
end
