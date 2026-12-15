-- s06: spawn camping. camper policies x victim behaviours x seeds.
-- Setup: lab.kill(1) at t0; P0 (armed leader) is placed at LX on the tick before the respawn; then the policy runs.
return function(lab)
  local C = lab.include("common")(lab)
  local SEEDS = tonumber(os.getenv and os.getenv("CAMP_SEEDS") or "") or 60
  local LX = 752

  -- victim behaviours: function(rel, p1, p0) -> buttons ; rel = ticks since its respawn (nil while dead / -k before)
  local V = {
    none = function(r) return nil end,
    up = function(r) return "up" end,
    down = function(r) return "down" end,
    toward = function(r) return "left" end,
    away = function(r) return "right" end,
    mash = function(r) if r and r % 4 == 0 then return "attack" end return nil end,
    holdatk = function(r) return "attack" end,
    jumps = function(r) if r and r % 6 == 0 then return "jump" end return nil end,
    upjump = function(r) if r and r >= 0 and r % 10 == 0 then return "up+jump" end return "up" end,
    awayjump = function(r) if r and r % 8 == 0 then return "right+jump" end return "right" end,
    -- reactive counter: stab when camper within 44 px, aim matching the camper's sword height guess (mid)
    counter = function(r, p1, p0)
      if not r or r < 0 then return nil end
      local dx = p1.x - p0.x
      if math.abs(dx) < 44 and r % 3 == 0 then return "attack" end
      return nil
    end,
    counter_up = function(r, p1, p0)
      if not r or r < 0 then return "up" end
      local dx = p1.x - p0.x
      if math.abs(dx) < 44 and r % 3 == 0 then return "up+attack" end
      return "up"
    end,
    counter_down = function(r, p1, p0)
      if not r or r < 0 then return "down" end
      local dx = p1.x - p0.x
      if math.abs(dx) < 44 and r % 3 == 0 then return "down+attack" end
      return "down"
    end,
  }
  local VORDER = { "none", "up", "down", "toward", "away", "mash", "holdatk", "jumps", "upjump", "awayjump", "counter", "counter_up", "counter_down" }

  -- camper policies: function(rel, p0, p1, st) -> buttons ; rel ticks since respawn (negative before)
  local function stab_policy(aim, D, k)
    return function(rel, p0, p1, st)
      if rel < 0 then return nil end
      local dx = p1.x - p0.x
      local a = aim ~= "" and ("+" .. aim) or ""
      if dx > D then return "right" .. a end
      if C.inv(1) <= k and (not st.last or rel - st.last >= 10) then st.last = rel; return "attack" .. a end
      return aim ~= "" and aim or nil
    end
  end
  local function fleche_policy(aim, D)
    return function(rel, p0, p1, st)
      if rel < 0 then return nil end
      local dx = p1.x - p0.x
      local a = aim ~= "" and ("+" .. aim) or ""
      if dx > D or (st.tapped and rel - st.tapped < 12) then return "right" .. a end
      if dx <= D and C.inv(1) <= 4 and (not st.tapped or rel - st.tapped >= 12) then st.tapped = rel; return "right+attack" .. a end
      return "right" .. a
    end
  end
  local function throw_policy(aim, start)
    return function(rel, p0, p1, st)
      local a = aim ~= "" and ("+" .. aim) or ""
      if rel < start then return nil end
      if rel < start + 8 then return "right" .. a end
      if rel < start + 22 then return "right+attack" .. a end
      return nil
    end
  end
  local P = {}
  local PORDER = {}
  local function addp(name, f) P[name] = f; PORDER[#PORDER + 1] = name end
  for _, aim in ipairs({ "", "up", "down" }) do
    addp("stab" .. aim .. "_D36", stab_policy(aim, 36, 3))
    addp("stab" .. aim .. "_D28", stab_policy(aim, 28, 2))
    addp("fleche" .. aim .. "_D60", fleche_policy(aim, 60))
  end
  addp("throw_s0", throw_policy("", 0))
  addp("throw_s4", throw_policy("", 4))

  local function trial(pol, vb, k)
    lab.reset()
    lab.kill(1)
    lab.run(118, nil, nil, { log = false })
    lab.place(0, { x = LX, facing = 1 })
    lab.run(1, nil, nil, { log = false })
    C.setseed(C.mix(k * 31 + 7))
    local rt, kill, cdead
    local st = {}
    lab.run(100, function(t, lab)
      local rel = rt and (t - rt) or -1
      return P[pol](rel, lab.p(0), lab.p(1), st)
    end, function(t, lab)
      local rel = rt and (t - rt) or nil
      return V[vb](rel, lab.p(1), lab.p(0))
    end, { log = false, each = function(t)
      if not rt and not lab.p(1).dead then rt = t end
      if rt and not kill and lab.p(1).dead then kill = t - rt end
      if rt and not cdead and lab.p(0).dead then cdead = t - rt end
    end, stop = function(t) return kill ~= nil or cdead ~= nil or (rt and t > rt + 80) end })
    return kill, cdead
  end
  lab.section("camp table: success% (median kill tick after respawn) / camper deaths")
  for _, pol in ipairs(PORDER) do
    local cells = {}
    for _, vb in ipairs(VORDER) do
      local ok, cd, ks = 0, 0, {}
      local n = SEEDS
      for k = 1, n do
        local kl, cdt = trial(pol, vb, k)
        if kl and not cdt then ok = ok + 1; ks[#ks + 1] = kl end
        if cdt then cd = cd + 1 end
      end
      table.sort(ks)
      local med = #ks > 0 and ks[math.floor((#ks + 1) / 2)] or -1
      local mn = #ks > 0 and ks[1] or -1
      cells[#cells + 1] = ("%s=%d%%(min%d,med%d)/d%d"):format(vb, math.floor(100 * ok / n + 0.5), mn, med, cd)
    end
    lab.note(("CAMP %s: %s"):format(pol, table.concat(cells, " ")))
  end
end
