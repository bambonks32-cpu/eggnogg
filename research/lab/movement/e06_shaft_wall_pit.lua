local function short(p) return ("%s/%.2f,%.2f/%.3f,%.3f/w%d/c%d/sp%d/col%02x"):format(p.st, p.x, p.y, p.vx, p.vy, p.wj, p.c88, p.sprite, p.col) end
-- ===== shafts
for _, width in ipairs({1, 2, 3, 4}) do
  BUILD = function()
    blank(11); box(0, 0, 32, 0, false)
    box(14, 1, 14, 10, true); box(15 + width, 1, 15 + width, 10, true)
  end
  local cx = tx(15) + width * 8
  local strategies = {
    { "spam no dir", function(t, p) return (t % 2 == 1) and "jump" or "" end },
    { "spam dir=sign(vx)", function(t, p) local d = (p and p.vx < 0) and "left" or "right"; return ((t % 2 == 1) and "jump+" or "") .. d end },
    { "spam dir=-sign(vx)", function(t, p) local d = (p and p.vx < 0) and "right" or "left"; return ((t % 2 == 1) and "jump+" or "") .. d end },
    { "spam dir toward nearer wall", function(t, p) local d = (p and p.x < cx) and "left" or "right"; return ((t % 2 == 1) and "jump+" or "") .. d end },
    { "spam dir away from nearer wall", function(t, p) local d = (p and p.x < cx) and "right" or "left"; return ((t % 2 == 1) and "jump+" or "") .. d end },
  }
  sec("shaft width " .. width)
  for _, s in ipairs(strategies) do
    for _, sw in ipairs({false, true}) do
      setup(cx - 3, sw, fy(11))
      local last
      local r = trace(300, function(t) return s[2](t, P(0)) end)
      -- trace's input fn doesn't get p; emulate by reading
      local miny, mint = 999, 0
      for t = 1, #r do if r[t].y < miny then miny, mint = r[t].y, t end end
      note(("w%d %s sword=%s: min y %.2f (height %.1f px) at t%d"):format(width, s[1], tostring(sw), miny, fy(11) - miny, mint))
    end
  end
end
