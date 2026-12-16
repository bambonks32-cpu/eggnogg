-- shared: kill the victim, wait for its respawn with a chosen seed, then let the leader push it.
local P = {}
-- returns { sx, sy (spawn), vdeath = {t,x,y} or nil, ldeath, vfinal }
function P.trial(lab, C, o)
  lab.reset()
  if o.build then o.build() end
  local Lp, V = o.leader or 0, 1 - (o.leader or 0)
  lab.place(Lp, { x = o.L, y = o.Ly, facing = o.lface or 1, sword = o.armed })
  lab.place(V, { x = o.vx0 or (o.L - 300), y = o.vy0, facing = 1 })
  lab.run(3, nil, nil, { log = false })
  lab.place(Lp, { x = o.L, y = o.Ly, facing = o.lface or 1, sword = o.armed })
  lab.run(2, nil, nil, { log = false })
  lab.kill(V)
  lab.run(119, nil, nil, { log = false })
  mod.game.set_rng_seed(o.seed)
  lab.run(4, nil, nil, { log = false, stop = function(t, L2) return not L2.p(V).dead end })
  local s = lab.p(V)
  local r = { sx = s.x, sy = s.y }
  if o.only_spawn then return r end
  local inL, inV = o.lin, o.vin
  local ins = {}
  ins[Lp + 1] = inL; ins[V + 1] = inV
  local minx, maxx = 1e9, -1e9
  local ev = C.watch(lab, o.T or 120, ins[1], ins[2], { each = function(t, L2)
    local p = L2.p(V); if not p.dead then minx = math.min(minx, p.x); maxx = math.max(maxx, p.x) end end })
  for _, e in ipairs(ev) do
    if e.dead and e.i == V and not r.vdeath then r.vdeath = e end
    if e.dead and e.i == Lp and not r.ldeath then r.ldeath = e end
  end
  r.minx, r.maxx = minx, maxx
  r.vf = lab.p(V)
  return r
end
-- leader controller: approach the victim to gap R, then action
function P.approach(lab, Lp, V, R, act, k0)
  local fired = nil
  return function(t, L2)
    if t < (k0 or 0) then return nil end
    local a, b = L2.p(Lp), L2.p(V)
    local dir = b.x > a.x and "right" or "left"
    local gap = math.abs(b.x - a.x)
    if fired then
      if act == "stab" or act == "lowstab" or act == "highstab" then
        if t == fired + 1 then return (act == "lowstab" and "down+" or act == "highstab" and "up+" or "") .. "attack" end
        if t - fired < 24 then return act == "lowstab" and "down" or act == "highstab" and "up" or nil end
        fired = nil return dir end
      if act == "fleche" then if t - fired < 30 then return nil end fired = nil return dir end
      if act == "walk" then return dir end
      if act == "slide" then return "down" end
      return nil
    end
    if gap <= R then
      fired = t
      if act == "stab" or act == "lowstab" or act == "highstab" then return nil end
      if act == "fleche" then return dir .. "+attack" end
      if act == "slide" then return dir .. "+down+jump" end
      return dir
    end
    return dir
  end
end
-- single action, then retreat (hold away) after `hold` ticks. acts: stab highstab lowstab walk slide fleche punch kick none
function P.once(lab, Lp, V, R, act, k0, hold)
  local fired
  hold = hold or 26
  return function(t, L2)
    if t < (k0 or 0) then return nil end
    local a, b = L2.p(Lp), L2.p(V)
    local dir = b.x > a.x and "right" or "left"
    local away = dir == "right" and "left" or "right"
    local gap = math.abs(b.x - a.x)
    if fired then
      local dt = t - fired
      if dt >= hold then return away end
      if act == "stab" or act == "punch" then return dt == 1 and "attack" or nil end
      if act == "highstab" then return dt == 1 and "up+attack" or "up" end
      if act == "lowstab" or act == "kick" then return dt == 1 and "down+attack" or "down" end
      if act == "walk" then return dir end
      if act == "slide" then return "down" end
      return nil
    end
    if gap <= R then
      fired = t
      if act == "walk" then return dir end
      if act == "slide" then return dir .. "+down+jump" end
      if act == "fleche" then return dir .. "+attack" end
      local want = dir == "right" and 1 or -1
      if a.facing ~= want then return dir end
      return nil
    end
    return dir
  end
end
return P
