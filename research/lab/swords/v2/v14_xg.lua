local C
local G = { up = "up", mid = "", down = "down" }
return function(lab)
  C = lab.include("common"); C.setup(lab)
  lab.section("A XG-SWD-1 jump-in: p0 jumps toward p1 (guard g1) from gap D, taps attack at jump tick a with aim (up/none/down)")
  for _, aim in ipairs({ "up", "mid", "down" }) do
    for _, g1 in ipairs({ "up", "mid", "down" }) do
      lab.table(("aim %s vs guard %s"):format(aim, g1), { 30, 45, 60, 75 }, { 1, 4, 8, 12, 16, 20 }, function(D, a)
        C.duel(D, { pre1 = G[g1] })
        local r = C.go(80, function(t) local s = "right" .. ((G[aim] ~= "") and ("+" .. G[aim]) or ""); if t == 1 then s = s .. "+jump" end; if t == a then s = s .. "+attack" end; if t > 40 then s = "" end; return s end, G[g1])
        return C.oc(r)
      end, { corner = "D\\a" })
    end
  end
  lab.section("B XG-SWD-2 parry: p1 stabs mid at t10 from gap G; p0 starts in up and switches to mid at t10+k (k=-10..10)")
  for _, gap in ipairs({ 24, 30, 40 }) do
    lab.table("parry gap " .. gap, { "toMid", "toDown" }, lab.range(-10, 10, 2), function(m, k)
      C.duel(gap, { pre0 = "up" })
      local r = C.go(60, function(t) if t < 10 + k then return "up" end; return (m == "toMid") and "" or "down" end, C.taps("", {10}))
      return C.oc(r)
    end, { corner = "switch\\k" })
  end
  lab.section("C XG-SWD-6 attack around landing: p0 jumps (in place / right held), presses attack at tick L relative to landing (-6..+2)")
  for _, h in ipairs({ "", "right" }) do
    local row = {}
    for L = -6, 2 do
      C.duel(200)
      -- find landing tick of a standing jump first
      lab.run(1, "jump", nil, { log=false })
      local land
      local s0 = lab.save()
      lab.run(60, h, nil, { log=false, stop = function(t) if C.st(0) ~= "jump" then land = t; return true end end })
      lab.load(s0)
      local r = C.go(60, function(t) local s = h; if t == land + L then s = s .. ((s ~= "") and "+" or "") .. "attack" end; return s end, nil)
      row[#row+1] = L .. ":" .. C.seq(r, 0)
    end
    lab.note(("hold '%s' (landing at jump tick ~%s): %s"):format(h, "?", table.concat(row, "  ")))
  end
end
