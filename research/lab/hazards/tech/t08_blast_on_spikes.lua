-- MAP=maps/hzG. Standing 26 px from a blast: on spikes you die on landing, on floor you live.
return function(lab)
  local C = lab.include("common")
  local function t(x) lab.reset() lab.place(1, { x = 560, facing = 1 }) lab.place(0, { x = x, facing = 1, sword = false }) lab.run(10, nil, nil, { log = false })
    C.trigger(968, 150) lab.run(80, nil, nil, { log = false }) return lab.p(0).dead end
  local a, b = t(942), t(994)
  lab.note(("t08 blast on spikes: on field dead=%s, on floor dead=%s -> %s"):format(tostring(a), tostring(b), (a and not b) and "WORKS" or "FAILS"))
end
