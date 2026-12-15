-- infinite climb attempt 2: wall jump, then stab at tA with direction H held, mash jump so the buffer fires at stab end.
-- Map blankarmed. Shaft w tiles (w=0: single left wall).
return function(lab)
  local C = lab.include("common")
  local FL = C.FLOOR - 0.15
  local function shaft(w) return function()
    C.box(14, 15, 3, 21); if w > 0 then C.box(16 + w, 17 + w, 3, 21) end
  end end
  -- one cycle policy. state machine driven by wall jumps.
  -- H: "dest" hold toward the wall we fly to, "back" hold toward the wall we left, "none".
  local function loop(w, tA, H, T, startHang, detail)
    C.setup(lab, C.cx(16) + 1, { draw = shaft(w), sword = true, facing = 1 })
    if startHang then lab.run(30, { {1,1,"jump"}, {1,30,"left"} }, nil, { log = false }) end
    local wjc, lastwj, dest, src = C.S(lab, 0).wj, -100, "right", "left"
    local cyc, recoil, landed = {}, 0, 0
    local rec = C.trace(lab, T, function(t, lab)
      local p = C.S(lab, 0)
      if p.wj > wjc and not p.grounded and p.st == "jump" then
        lastwj = t - 1
        if p.vx > 0 then dest, src = "right", "left" else dest, src = "left", "right" end
        cyc[#cyc + 1] = { t = t - 1, h = FL - p.y }
      end
      wjc = p.wj
      if p.frz > 0 then recoil = recoil + 1 end
      local b = {}
      if t == 1 and not startHang then b[#b + 1] = "jump" end
      local k = t - lastwj
      if k == tA then b[#b + 1] = "attack" elseif t % 2 == 0 then b[#b + 1] = "jump" end
      if p.st == "jump" and k > tA then
        b[#b + 1] = dest
      elseif H == "dest" then b[#b + 1] = dest elseif H == "back" then b[#b + 1] = src end
      if w == 0 then
        -- single wall: steer back to the wall when free
        if p.st == "jump" and k > tA then b[#b] = "left" end
      end
      return table.concat(b, "+")
    end)
    for t = 2, T do if rec[t].grounded and not rec[t - 1].grounded then landed = landed + 1 end end
    local hs = {}
    for i = 1, math.min(#cyc, 12) do hs[#hs + 1] = ("%.0f"):format(cyc[i].h) end
    local m = 1e9; for t = 1, T do m = math.min(m, rec[t].y) end
    if detail then
      for t = 1, math.min(T, 80) do lab.note(("D t%d %s"):format(t, C.fmt(rec[t]))) end
    end
    return ("%dcy max%.0f L%d R%d | %s"):format(#cyc, FL - m, landed, recoil, table.concat(hs, ","))
  end
  lab.section("A cycles: wall-jump heights in sequence (start from a hang at ~24 px on the left wall)")
  for _, H in ipairs({ "dest", "back", "none" }) do
    lab.table("H=" .. H .. ": cycles, max, landings, frozen ticks | height of each wall jump", { 0, 1, 2, 3 }, { 1, 2, 3, 4, 6, 8 }, function(w, tA)
      return loop(w, tA, H, 400, true)
    end, { corner = "w\\tA" })
  end
  lab.section("B detail w1 tA=1 back")
  loop(1, 1, "back", 80, true, true)
end
