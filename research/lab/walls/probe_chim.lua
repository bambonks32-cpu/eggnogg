return function(lab)
  local L = lab.include("twlib")
  for _, side in ipairs({ "L", "R" }) do
    local f = lab.include("ref_chimney")
    -- re-run manually with a trace of transitions
    local pst, pwj, pf
    local orig = lab.run
    lab.run = function(n, a, b, o)
      o = o or {}
      local each = o.each
      o.each = function(t) if each then each(t) end
        local p = lab.p(0); local st = L.st(lab, 0); local w = L.wj(lab)
        if n == 900 and (st ~= pst or w ~= pwj or p.facing ~= pf) and t < 460 then
          lab.note(("%s t%d %s wj%d f%d x%.1f h%.1f vx%.2f vy%.2f frz%d"):format(side, t, st, w, p.facing, p.x, L.FL - p.y, p.vx, p.vy, L.frz(lab))) end
        pst, pwj, pf = st, w, p.facing end
      return orig(n, a, b, o)
    end
    f(lab, side)
    lab.run = orig
  end
end
