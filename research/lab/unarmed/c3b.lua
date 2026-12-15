-- c3b: knockback distance during stun only, by victim input held after the hit; per-tick vx trace for kick
local KN = {
  { "punchU", 14, false, { { 1, 200, "up" }, { 4, 4, "up+attack" } } },
  { "kickU", 28, false, { { 1, 200, "up" }, { 4, 4, "up+attack" } } },
  { "hop", 28, false, { { 1, 1, "down+T+jump+attack" } } },
  { "airkick", 50, false, { { 1, 1, "T+jump" }, { 1, 14, "T" }, { 15, 15, "attack" } } },
}
return function(L) lab = L
  for _, kn in ipairs(KN) do
    local out = {}
    for _, vi in ipairs({ "none", "T", "A", "up", "down", "jump", "T+jump" }) do
      setup2(0, 760, 1, 1, 760 + kn[2], -1)
      local h, xh, xe, vt
      vt = {}
      trial(0, 1, kn[4], function(t) if h and vi ~= "none" then return vi end end, 100, { vdirf = -1, each = function(t)
        local p = lab.p(1)
        if not h and HP(1) < 100 then h = t; xh = p.x end
        if h and S(1) == "stun" then xe = p.x; if #vt < 30 then vt[#vt + 1] = fmt("%.2f", p.vx) end end end })
      out[#out + 1] = fmt("%s:%.1f", vi, (xe or 0) - (xh or 0))
      if vi == "none" or vi == "T" then N("VXTRACE %s %s: %s", kn[1], vi, table.concat(vt, " ")) end
    end
    N("STUNDX %-7s %s", kn[1], table.concat(out, " "))
  end
end
