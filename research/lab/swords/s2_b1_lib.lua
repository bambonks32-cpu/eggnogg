-- Block B: frame advantage and punish search after duel events.
local C
local function L(...) return { ... } end
local EVS = {
  { name = "blkM20", gap = 20, p0 = { { 1, 1, "attack" } } },
  { name = "blkM26", gap = 26, p0 = { { 1, 1, "attack" } } },
  { name = "blkM30", gap = 30, p0 = { { 1, 1, "attack" } } },
  { name = "blkM36", gap = 36, p0 = { { 1, 1, "attack" } } },
  { name = "blkM40", gap = 40, p0 = { { 1, 1, "attack" } } },
  { name = "blkH30", gap = 30, pre0 = "up", pre1 = "up", p0 = { { 1, 300, "up" }, { 1, 1, "attack" } }, p1 = { { 1, 300, "up" } } },
  { name = "blkL30", gap = 30, pre0 = "down", pre1 = "down", p0 = { { 1, 300, "down" }, { 1, 1, "attack" } }, p1 = { { 1, 300, "down" } } },
  { name = "blkH20", gap = 20, pre0 = "up", pre1 = "up", p0 = { { 1, 300, "up" }, { 1, 1, "attack" } }, p1 = { { 1, 300, "up" } } },
  { name = "blkL20", gap = 20, pre0 = "down", pre1 = "down", p0 = { { 1, 300, "down" }, { 1, 1, "attack" } }, p1 = { { 1, 300, "down" } } },
  { name = "whiff50", gap = 50, p0 = { { 1, 1, "attack" } }, contact = 1 },
  { name = "whiff56", gap = 56, p0 = { { 1, 1, "attack" } }, contact = 1 },
  { name = "pressOff", gap = 20, p0 = { { 1, 300, "up" }, { 12, 12, "attack" } } },
  { name = "pressDis", gap = 20, p0 = { { 1, 300, "up" }, { 4, 4, "attack" } } },
  { name = "selfOff", gap = 20, pre1 = "up", p0 = { { 1, 1, "attack" } }, p1 = { { 1, 300, "up" } } },
  { name = "clashM30", gap = 30, p0 = { { 1, 1, "attack" } }, p1 = { { 1, 1, "attack" } } },
  { name = "fleBlk", gap = 120, search = "fleche" },
  { name = "jumpBlk", gap = 40, search = "jump" },
  { name = "throwBlk", gap = 0, search = "throw" },
}
local function base(list) return C.sched(list or {}) end
local function setup(ev) C.duel2(ev.gap, { pre0 = ev.pre0, pre1 = ev.pre1, x0 = ev.x0 }) end
local function contact_of(r) local c = 999
  for _, k in ipairs({ "b0", "b1", "fs0", "fs1", "l0", "l1", "d0", "d1" }) do if r[k] and r[k] < c then c = r[k] end end
  return c ~= 999 and c or nil end
local function resolve(ev, lab)
  if ev.search == "fleche" then
    for s = 10, 50 do
      setup(ev); local l = { { 1, 300, "right" }, { s, s, "attack" } }
      local r = C.trial(120, base(l), nil)
      if not r.d0 and not r.d1 and (r.b0 or r.b1) then ev.p0 = l; ev.desc = "fleche tap s" .. s; return true end
    end
  elseif ev.search == "jump" then
    for a = 1, 26 do
      setup(ev); local l = { { 1, 300, "right" }, { 1, 1, "jump" }, { 1 + a, 1 + a, "attack" } }
      local r = C.trial(120, base(l), nil)
      if not r.d0 and not r.d1 and (r.b0 or r.b1) then ev.p0 = l; ev.desc = "jump-in mid a" .. a; return true end
    end
  elseif ev.search == "throw" then
    for gap = 100, 240, 10 do
      for _, g in ipairs({ "", "up", "down" }) do
        ev.gap = gap; ev.pre1 = g; ev.x0 = 640
        setup(ev); local l = { { 1, 300, "right" }, { 2, 18, "attack" } }
        local flipt
        local lastvx
        local r = C.trial(160, base(l), g, { each = function(t)
          for _, th in ipairs(lab.things()) do if th.type == 2 then
            if lastvx and lastvx > 0.5 and th.vx < 0 and not flipt then flipt = t end; lastvx = th.vx end end end })
        if not r.d0 and not r.d1 and flipt then ev.p0 = l; ev.p1 = { { 1, 300, g } }; ev.contact = flipt
          ev.desc = ("run throw N from gap %d, guard '%s', deflect tick %d"):format(gap, g, flipt); return true end
      end
    end
  end
  return false
end
local RESP_ARMED = { "SH", "SM", "SL", "JL6", "JL10", "JM10", "W", "T" }
local RESP_UN = { "A", "HK", "JA" }
local ESC = { "pas", "H", "M", "L", "jb", "sa", "du", "wb" }
local function resp_input(R, n, side, hs)
  local fw = side == 0 and "right" or "left"
  local hold = ({ SH = "up", SM = "", SL = "down" })[R]
  if hold then return C.sched({ { hs, 300, hold }, { n, n, "attack" } }) end
  if R == "JL6" then return C.sched({ { n, 300, fw .. "+down" }, { n, n, "jump" }, { n + 6, n + 6, "attack" } }) end
  if R == "JL10" then return C.sched({ { n, 300, fw .. "+down" }, { n, n, "jump" }, { n + 10, n + 10, "attack" } }) end
  if R == "JM10" then return C.sched({ { n, 300, fw }, { n, n, "jump" }, { n + 10, n + 10, "attack" } }) end
  if R == "W" then return C.sched({ { n, 300, fw } }) end
  if R == "T" then return C.sched({ { n, 300, fw }, { n + 1, n + 17, "attack" } }) end
  if R == "A" then return C.sched({ { n, n, "attack" } }) end
  if R == "HK" then return C.sched({ { n, n, fw .. "+down+jump+attack" } }) end
  if R == "JA" then return C.sched({ { n, 300, fw }, { n, n, "jump" }, { n + 8, n + 8, "attack" } }) end
end
local function esc_input(E, side)
  local bw = side == 0 and "left" or "right"
  if E == "H" then return function() return "up" end end
  if E == "M" then return function() return "" end end
  if E == "L" then return function() return "down" end end
  if E == "jb" then return function(t) return (t % 2 == 0) and (bw .. "+jump") or bw end end
  if E == "sa" then return function(t) return (t % 2 == 0) and "attack" or "" end end
  if E == "du" then return function(t) return (t % 3 == 0) and "down+jump" or "down" end end
  if E == "wb" then return function() return bw end end
  return nil
end
local function compose(baseL, ov, from)
  local b = base(baseL)
  return function(t, lab) if ov and t >= from then return ov(t, lab) or "" end; return b(t) end
end
return function(lab, names)
  C = lab.include("s2_common"); C.setup(lab)
  local want = {}; for _, n in ipairs(names) do want[n] = true end
  for _, ev in ipairs(EVS) do if want[ev.name] then
    lab.section("event " .. ev.name)
    if ev.search and not resolve(ev, lab) then lab.note("EVENT " .. ev.name .. " not found"); goto continue end
    setup(ev)
    local r = C.trial(200, base(ev.p0), base(ev.p1))
    local c = ev.contact or contact_of(r)
    if not c then lab.note("EVENT " .. ev.name .. " no contact: " .. C.oc(r)); goto continue end
    setup(ev)
    local a0 = C.first_act(0, 120, base(ev.p1), "jump", "jump", base(ev.p0), c + 1)
    local a1 = C.first_act(1, 120, base(ev.p0), "jump", "jump", base(ev.p1), c + 1)
    lab.note(("EVENT %s %s: outcome %s contact t%d; first jump p0 t%s p1 t%s; p1 ahead by %s"):format(ev.name, ev.desc or "", C.oc(r), c,
      tostring(a0), tostring(a1), (a0 and a1) and tostring(a0 - a1) or "?"))
    for _, P in ipairs({ 0, 1 }) do
      local V = 1 - P
      setup(ev)
      local Parmed = C.armed(P)
      -- armed state at contact matters (disarm): check after event
      lab.run(c + 1, base(ev.p0), base(ev.p1), { log = false })
      Parmed = C.armed(P)
      local Varmed = C.armed(V)
      local RS = Parmed and RESP_ARMED or RESP_UN
      local guaranteed, near = {}, {}
      lab.table(("%s punisher p%d (%s) vs p%d (%s): columns = ticks after contact; cell = escapes killed of %d (G all), x = punisher died in some"):format(ev.name, P,
        Parmed and "armed" or "unarmed", V, Varmed and "armed" or "unarmed", #ESC), RS, lab.range(1, 43, 2), function(R, kk)
        local n = c + kk
        local hs = math.max(c + 1, n - 4)
        local k, died, surv = 0, false, {}
        for _, E in ipairs(ESC) do
          setup(ev)
          local pin = compose(P == 0 and ev.p0 or ev.p1, resp_input(R, n, P, hs), hs)
          if not (R == "SH" or R == "SM" or R == "SL") then pin = compose(P == 0 and ev.p0 or ev.p1, resp_input(R, n, P, hs), n) end
          local vin = compose(V == 0 and ev.p0 or ev.p1, esc_input(E, V), E == "pas" and 999 or c + 1)
          local rr = C.trial(160, P == 0 and pin or vin, P == 0 and vin or pin)
          local dP, dV = rr["d" .. P], rr["d" .. V]
          if dV and not dP then k = k + 1 else surv[#surv + 1] = E end
          if dP then died = true end
        end
        if k == #ESC then guaranteed[#guaranteed + 1] = R .. "@+" .. kk end
        if k >= #ESC - 2 and not died then near[#near + 1] = R .. "@+" .. kk .. "{" .. table.concat(surv, ",") .. "}" end
        return (k == #ESC and "G" or tostring(k)) .. (died and "x" or "")
      end, { corner = "resp\\n" })
      lab.note(("GUAR %s P%d: %s"):format(ev.name, P, table.concat(guaranteed, " ")))
      lab.note(("NEAR %s P%d (survivors in braces, punisher never died): %s"):format(ev.name, P, table.concat(near, " ")))
    end
    ::continue::
  end end
end
