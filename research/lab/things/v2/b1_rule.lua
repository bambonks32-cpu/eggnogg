-- b1: the throw rule (ground, air, stance, fencing range, re-press, facing) for both players
local T, F

-- run one trial; who = thrower; segs = input for the thrower written for facing right
-- press = tick of the attack press (for relative times). returns cell string and watcher
local function trial(lab, who, setupo, n, segs, press)
  setupo.who = who
  if who == 1 then
    setupo.x, setupo.ox = 1584 - (setupo.x or 600), 1584 - (setupo.ox or 1000)
    setupo.f, setupo.of = -(setupo.f or 1), -(setupo.of or -1)
  end
  T.setup(lab, setupo)
  local w = T.watch(lab, who)
  local in_ = who == 0 and segs or T.mirror(segs)
  local states_after = {}
  local was4, leave4, leave_to, airrel
  local pvx_press, pvx_rel
  lab.run(n, who == 0 and in_ or nil, who == 1 and in_ or nil, { log = false, each = T.chain(w.each, function(t, lab)
    T.god(lab, 1 - who)
    local p = lab.p(who)
    if t == press then pvx_press = p.vx end
    if p.state == 4 then was4 = true elseif was4 and not leave4 then leave4 = t; leave_to = p.state end
    if w.ptr and w.t0 == t then airrel = not p.grounded; pvx_rel = p.vx end
  end) })
  local cell
  if w.ptr then cell = F("T%d%s", w.t0 - press, airrel and "a" or "g")
  elseif leave4 then cell = F("x%d>%d", leave4 - press, leave_to)
  elseif was4 then cell = "4?" else cell = "-" end
  return cell, w, pvx_press, pvx_rel
end

return function(lab)
  T = lab.include("tl"); F = T.F
  -- R1 ground: run r ticks then press attack at r+1 held L
  for who = 0, 1 do
    local Ls = { 1, 2, 4, 5, 6, 7, 8, 10, 12, 13, 14, 15, 16, 40 }
    lab.table(F("R1 ground throw, thrower p%d: rows run ticks before press, cols attack hold length", who),
      { 1, 2, 4, 8, 30 }, Ls, function(r, L)
        local P = r + 1
        local cell = trial(lab, who, {}, P + 60, { {1, P + 60, "right"}, {P, P + L - 1, "attack"} }, P)
        return cell
      end, { corner = "run" })
  end
  -- R1 details: one full-run throw, both players, velocities and state sequence
  for who = 0, 1 do
    local P = 31
    local cell, w, a, b = trial(lab, who, {}, 150, { {1, 150, "right"}, {P, P + 20, "attack"} }, P)
    lab.note(F("R1d p%d run30 throw: %s | seq %s | pvx at press %.3f at release %.3f | %s", who, cell, w.seqs(), a or 0, b or 0, w.summary()))
  end
  -- R1b direction released during the wind-up (after the press)
  lab.table("R1b run30, press attack held 20, direction released k ticks after the press",
    { 0 }, { 0, 1, 2, 5, 10, 14, 15 }, function(_, k)
      local P = 31
      return (trial(lab, 0, {}, 120, { {1, P + k - 1, "right"}, {P, P + 20, "attack"} }, P))
    end)
  -- R2 tap then re-press at +k (held to 40)
  lab.table("R2 run30, tap attack 1 tick at P, re-press at P+k and hold", { 0 }, { 2, 3, 4, 5, 6, 7, 8, 10, 14, 16 }, function(_, k)
    local P = 31
    return (trial(lab, 0, {}, 130, { {1, 130, "right"}, {P, P, "attack"}, {P + k, P + 40, "attack"} }, P))
  end)
  -- R2b: hold, release at tick r, re-press at r+g
  lab.table("R2b run30, hold attack 1..r, re-press at P+r+g", { 2, 4, 6 }, { 1, 2, 3, 5 }, function(r, g)
    local P = 31
    return (trial(lab, 0, {}, 130, { {1, 130, "right"}, {P, P + r - 1, "attack"}, {P + r + g - 1, P + 40, "attack"} }, P))
  end, { corner = "held" })
  -- R3 air: standing jump at tick 1, press attack at j, hold L
  for who = 0, 1 do
    lab.table(F("R3 air throw p%d: rows press tick after jump press, cols hold length (a=released airborne, g=on ground)", who),
      { 1, 2, 3, 5, 10, 15, 20, 25, 30, 33, 34, 35, 36, 37, 38 }, { 1, 5, 6, 7, 10, 14, 15, 40 }, function(j, L)
        return (trial(lab, who, {}, j + 70, { {1, 1, "jump"}, {j, j + L - 1, "attack"} }, j))
      end, { corner = "press" })
  end
  -- R3b air throw with a running jump
  lab.table("R3b running jump (run 30, jump at 31), press attack at 31+j held 20", { 0 }, { 0, 1, 2, 5, 10, 20, 30, 35, 40 }, function(_, j)
    local P = 31 + j
    return (trial(lab, 0, {}, P + 60, { {1, P + 60, "right"}, {31, 31, "jump"}, {P, P + 20, "attack"} }, P))
  end)
  -- R4 from stance: direction pressed d ticks before the attack press (negative: after), toward and away
  for _, dir in ipairs({ "right", "left" }) do
    lab.table(F("R4 stance, %s pressed d ticks before attack (attack held 20), opponent far", dir), { 0 },
      { -3, -2, -1, 0, 1, 2, 3, 5, 10 }, function(_, d)
        local P = 20
        return (trial(lab, 0, {}, 80, { {P - d, 80, dir}, {P, P + 19, "attack"} }, P))
      end)
  end
  -- R5 fencing range: stance, opponent at gap g facing toward/away, right held 3 ticks before the press
  for _, of in ipairs({ -1, 1 }) do
    lab.table(F("R5 stance, right 3 ticks then attack held 20, opponent gap g facing %s", of == -1 and "toward" or "away"),
      { 0 }, { 14, 20, 30, 40, 50, 56, 57, 58, 59, 60, 64, 80 }, function(_, g)
        local P = 20
        return (trial(lab, 0, { x = 700, ox = 700 + g, of = of, osword = true }, 60, { {P - 3, 60, "right"}, {P, P + 19, "attack"} }, P))
      end)
  end
  -- R5b same but running in from far (run 30 ticks starting at gap 140, press when gap ~ g)
  -- R6 facing reversal during the wind-up: run right 30, press attack held 20, at wind-up tick k hold left instead
  lab.table("R6 run30 right, press held; switch to LEFT at press+k: sword vx sign / thrower facing at release", { 0 },
    { 0, 1, 3, 7, 12, 14 }, function(_, k)
      local P = 31
      local cell, w = trial(lab, 0, {}, 120, { {1, P + k - 1, "right"}, {P + k, 120, "left"}, {P, P + 20, "attack"} }, P)
      local s = w.trace[1]
      return cell .. (s and F(" vx%.2f", s.vx) or "")
    end)
  -- R7 throwing toward the opponent who is behind you while running away: does try_throw turn you?
  local cell, w = trial(lab, 0, { x = 700, ox = 600, of = 1 }, 120, { {1, 120, "right"}, {31, 51, "attack"} }, 31)
  lab.note(F("R7 run right away from opponent behind (left): %s | %s", cell, w.summary()))
  cell, w = trial(lab, 0, { x = 700, ox = 600, of = 1 }, 120, { {1, 30, "right"}, {31, 120, "left"}, {31, 51, "attack"} }, 31)
  lab.note(F("R7b run right, at press hold left (toward opponent behind): %s | %s", cell, w.summary()))
end
