-- Shared helpers for the tech/ demos. Each demo prints "WORKS <name> <ticks>" or "FAILS <name> <why>".
local D = {}
function D.result(lab, name, ok, ticks, why)
  if ok then lab.note(("WORKS %s %s"):format(name, tostring(ticks))) else lab.note(("FAILS %s %s"):format(name, why or "")) end
end
-- One press family from the start of a map: pol(t) -> buttons; returns first tick P1 is dead, first tick P0 is dead.
function D.opening(lab, pol, cpu, n)
  local C = lab.include("common")
  C.start(lab, { cpu = cpu })
  local kill, die
  lab.run(n or 150, pol, nil, { log = false, stop = function(t)
    if not kill and lab.p(1).state == 8 then kill = t end
    if not die and lab.p(0).state == 8 then die = t end
    return kill or die end })
  return kill, die
end
-- Replay a route string; returns the end tick (nil if it did not finish) and the state table.
function D.route(lab, opp, unarmed, str, seed)
  local P = lab.include("planner"); local R = lab.include("replay")
  local s = P.sim(lab, R.parse(lab, str), R.spec(lab, opp, unarmed, seed))
  return s.t_end, s
end
return D
