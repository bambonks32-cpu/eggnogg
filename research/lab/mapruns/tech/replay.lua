-- Replay helpers: parse "name@t name@t ..." into a plan; standard specs per opponent.
local R = {}
function R.parse(lab, s)
  local P = lab.include("planner"); local O = lab.include("openings")
  local plan = {}
  for name, t in s:gmatch("([%w_]+)@(%d+)") do
    local a = P.A[name] or (name:sub(1, 5) == "open_" and O[name:sub(6)])
    assert(a, "unknown action " .. name)
    plan[#plan + 1] = { t = tonumber(t), name = name, parts = a.parts }
  end
  return P.sorted(plan)
end
function R.spec(lab, opp, unarmed, seed)
  local B = lab.include("bot")
  local spec = { max = 3500, stuck = 400, cpu = opp == "cpu", seed = seed, block_limit = 100000 }
  if opp == "none" then
    spec.setup = function(lab) lab.kill(1) if unarmed then lab.place(0, { sword = false }) end end
    spec.each = function(T, lab, st) B.park(lab) end
  end
  return spec
end
-- end tick or "D<tick>" (runner died) or "x<best x>"
function R.res(s)
  if s.t_end then return tostring(s.t_end) end
  if #s.d0 > 0 then return "D" .. s.d0[1] end
  return ("x%.0f"):format(s.best_x or 0)
end
return R
