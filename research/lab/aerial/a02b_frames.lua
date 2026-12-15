-- a02: air attack frame data sweep: armed/unarmed x held direction x press length x press tick (standing jump, opponent far)
return function(lab)
  local C = lab.include("common"); C.setup(lab)
  local A = lab.include("common2"); A.setup(lab, C)
  local DIRS = { none = "", fwd = "right", back = "left", up = "up", down = "down", dfwd = "down+right", ufwd = "up+right", awayturn = "right", awaynone = "" }
  local DORDER = { "down", "dfwd", "ufwd", "awayturn", "awaynone" }
  local LENS = { 1, 3, 6, 10, 15, 60 }
  local KS = { 1, 2, 4, 8, 12, 17, 22, 26, 30, 33, 34, 35 }
  for _, armed in ipairs({ true, false }) do
    for _, dn in ipairs(DORDER) do
      for _, len in ipairs(LENS) do
        for _, k in ipairs(KS) do
          lab.reset()
          lab.place(0, { x = 700, facing = dn:sub(1,4) == "away" and -1 or 1, sword = armed })
          lab.place(1, { x = 1040, facing = -1, sword = false })
          lab.run(20, nil, nil, { log = false })
          local d = DIRS[dn]
          local function inp(t)
            local s = (t >= 2) and d or ""
            if t == 1 then s = s .. "+jump" end
            if t >= k + 1 and t < k + 1 + len then s = s .. "+attack" end
            return s
          end
          local r = A.rec()
          lab.run(90, inp, nil, { log = false, each = function(t) A.step(r, t, 0) end })
          local P = k + 1
          local pre = r.vx[P - 1] or 0
          lab.note(("%s %-8s len%2d press_t%2d | %s | thrust %s unarm %s pass %s retr %s | land %s thrown %s | vx %.2f>%.2f>%.2f vy %.2f>%.2f x_end %.1f")
            :format(armed and "ARM" or "UNA", dn, len, P, A.seq(r), A.span(r, 0x10, P), A.span(r, 0x20, P), A.span(r, 0x400, 0),
              A.span(r, 0x04, P), tostring(r.land), tostring(r.thrown and (r.thrown - P)), pre, r.vx[P] or 0, r.vx[P + 3] or 0,
              r.vy[P - 1] or 0, r.vy[P] or 0, r.x[90]) .. " face_end " .. lab.p(0).facing)
        end
      end
    end
  end
end
