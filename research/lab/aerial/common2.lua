-- aerial helpers on top of common.lua
local A = {}
local lab, C
function A.setup(l, c) lab = l; C = c end
-- record flag spans of selected bits over a run; returns table with per-bit {first,last} and seq
function A.rec()
  local r = { bits = {}, seq = {}, cur = nil, land = nil, air = nil, thrown = nil, vx = {}, vy = {}, y = {}, x = {}, st = {} }
  return r
end
local BITS = { 0x10, 0x20, 0x400, 0x04, 0x02, 0x8000 }
function A.step(r, t, i)
  i = i or 0
  local fl = C.flags(i)
  for _, b in ipairs(BITS) do
    if bit.band(fl, b) ~= 0 then
      local s = r.bits[b]
      if not s then r.bits[b] = { t, t, 1 } else s[2] = t; s[3] = s[3] + 1 end
    end
  end
  local sh = C.sh(i)
  if sh ~= r.cur then r.cur = sh; r.seq[#r.seq + 1] = t .. sh end
  local p = lab.p(i)
  r.x[t], r.y[t], r.vx[t], r.vy[t], r.st[t] = p.x, p.y, p.vx, p.vy, sh
  if p.grounded then if r.air and not r.land then r.land = t end else r.air = r.air or t end
  if not C.armed(i) and r.wasarmed and not r.thrown then r.thrown = t end
  r.wasarmed = C.armed(i)
end
function A.span(r, b, rel)
  local s = r.bits[b]
  if not s then return "-" end
  rel = rel or 0
  return ("%d-%d"):format(s[1] - rel, s[2] - rel)
end
function A.seq(r) return table.concat(r.seq, ",") end

-- defender behaviours: returns (pre-input for settling, input function during the trial)
-- t is the trial tick; o.s = tick of the defender's action (stab/throw/jump), relative to the trial
function A.def(kind, o)
  o = o or {}
  local s = o.s or 1
  if kind == "hi" then return "up", "up"
  elseif kind == "mid" or kind == "una" or kind == "idle" then return nil, nil
  elseif kind == "lo" then return "down", "down"
  elseif kind == "duck" then return { {1, 40, "down"}, {25, 25, "jump"} }, "down"
  elseif kind == "stab" then return nil, { {s, s, "attack"} }
  elseif kind == "stabhi" then return "up", function(t) return t == s and "up+attack" or "up" end
  elseif kind == "stablo" then return "down", function(t) return t == s and "down+attack" or "down" end
  elseif kind == "jump" then return nil, { {s, s, "jump"} }
  elseif kind == "runin" then return nil, "left"
  elseif kind == "throw" then return nil, { {1, 200, "left"}, {s, s + 20, "attack"} }
  elseif kind == "fleche" then return nil, { {1, 200, "left"}, {s, s, "attack"} }
  elseif kind == "kick" then return nil, { {s, s, "attack"} }
  end
  error("unknown defender " .. tostring(kind))
end
-- run a trial and classify. returns code char and info table
function A.trial(n, in0, in1, opt)
  opt = opt or {}
  local info = { }
  local hp0, hp1 = C.hp(0), C.hp(1)
  local a0, a1 = C.armed(0), C.armed(1)
  lab.run(n, in0, in1, { log = opt.log or false, stop = opt.stop, each = function(t)
    if not info.d0 and C.dead(0) then info.d0 = t end
    if not info.d1 and C.dead(1) then info.d1 = t end
    local h0, h1 = C.hp(0), C.hp(1)
    if h0 < hp0 and not C.dead(0) then info.h0 = (info.h0 or 0) + (hp0 - h0); info.th0 = info.th0 or t end
    if h1 < hp1 and not C.dead(1) then info.h1 = (info.h1 or 0) + (hp1 - h1); info.th1 = info.th1 or t end
    hp0, hp1 = h0, h1
    if C.st(1) == "duck" and C.b(1, 0x88) == 2 then info.sq1 = info.sq1 or t end
    if C.st(0) == "duck" and C.b(0, 0x88) == 2 then info.sq0 = info.sq0 or t end
    if bit.band(C.flags(0), 8) ~= 0 or bit.band(C.flags(1), 8) ~= 0 then info.blk = info.blk or t end
    if a0 and not C.armed(0) and not info.l0 then info.l0 = t end
    if a1 and not C.armed(1) and not info.l1 then info.l1 = t end
    if opt.each then opt.each(t, info) end
  end })
  local c
  if info.d0 and info.d1 then c = (info.d0 == info.d1) and "T" or (info.d1 < info.d0 and "k" or "x")
  elseif info.d1 then c = "K" elseif info.d0 then c = "X"
  elseif info.h1 and info.h0 then c = "t"
  elseif info.h1 then c = tostring(math.min(9, math.floor(info.h1 / 12.5 + 0.5)))
  elseif info.h0 then c = "-"
  elseif info.sq1 then c = "S" elseif info.sq0 then c = "s"
  elseif info.blk then c = "b" else c = "." end
  if info.l1 and not info.d1 then c = c .. "d" end
  if info.l0 and not info.d0 and not info.thrownok then c = c .. "D" end
  return c, info
end
return A
