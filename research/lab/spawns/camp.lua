-- camping engine: lab.include("camp")(lab) -> E
return function(lab)
  local E = {}
  local TWO32 = 4294967296
  local function mul32(a, b)
    local al = a % 65536
    local ah = (a - al) / 65536
    return (((ah * b) % 65536) * 65536 + al * b) % TWO32
  end
  local function xor32(a, b) return bit.bxor(a, b) % TWO32 end
  -- one mrand step: returns new seed, 16-bit result
  function E.mrand(s)
    local u = (mul32(s, 0x41C64E6D) + 0x3039) % TWO32
    local m = (u % 2 == 1) and 0xD0000001 or 0
    local ns = xor32(xor32(math.floor(u / 2), u), m)
    return ns, math.floor(ns / 65536)
  end
  -- k-th draw (1-based) from seed s
  function E.draw(s, k)
    local r
    for _ = 1, k do s, r = E.mrand(s) end
    return r
  end
  function E.dist(seed, k) return 16 * (4 + 2 * E.draw(seed, k or 3) / 65535) end
  function E.spot(L, seed, g, k) g = g or 1; return 16 * math.floor((L + g * E.dist(seed, k)) / 16) + 8 end
  function E.setseed(s) lab.poke(0x496DA0, 0, "u32", s % TWO32) end
  function E.getseed() return lab.peek(0x496DA0, 0, "u32") % TWO32 end
  -- seeds giving spot x for leader L (goal g)
  function E.seeds_for(L, x, n, g, start)
    local out, s = {}, start or 1
    while #out < (n or 1) and s < 200000 do
      local cand = (s * 2654435761 + 977) % TWO32
      if E.spot(L, cand, g) == x then out[#out + 1] = cand end
      s = s + 1
    end
    return out
  end
  function E.inv(i) return lab.peek(i, 0x7C, "i32") end
  function E.frz(i) return lab.peek(i, 0x0D, "u8") end

  -- victim behaviours: f(r, me, other) -> buttons ; r = ticks since appearance (0 = appearance tick)
  local function tw(me, o) return o.x > me.x and "right" or "left" end
  local function aw(me, o) return o.x > me.x and "left" or "right" end
  E.V = {
    none = function() return nil end,
    up = function() return "up" end,
    tw = function(r, me, o) return tw(me, o) end,
    aw = function(r, me, o) return aw(me, o) end,
    atk = function() return "attack" end,
    jump = function() return "jump" end,
    gup = function(r) if r >= 1 then return "up" end end,
    gdown = function() return "down" end,
    duck = function(r) if r == 7 or r == 8 then return "down+jump" end return "down" end,
    atk7 = function(r) if r == 7 then return "attack" end end,
    mash = function(r) if r >= 7 and r % 3 == 1 then return "attack" end end,
    thr = function(r) if r <= 8 then return "attack" end end,
    runat = function(r, me, o) if r >= 1 then return tw(me, o) end end,
    runaway = function(r, me, o) if r >= 1 then return aw(me, o) end end,
    jumpaway = function(r, me, o) if r >= 1 then return aw(me, o) .. ((r == 7 or r == 8) and "+jump" or "") end end,
    upatk = function(r) if r >= 1 then return (r == 7) and "up+attack" or "up" end end,
    dnatk = function(r) return (r == 7) and "down+attack" or "down" end,
  }
  E.VORDER = { "none", "up", "tw", "aw", "atk", "jump", "gup", "gdown", "duck", "atk7", "mash", "thr", "runat", "runaway", "jumpaway", "upatk", "dnatk" }

  -- one camping trial.
  -- o: camper (0|1), lx, cface, cvx, cy (camper y, default floor), csword, vsword, seed, cpol(r, me, other, st), vpol(r, me, other), maxr
  -- returns res {spot, kill (r of victim death), cdead (r of camper death), land, vul}
  function E.trial(o)
    local c = o.camper or 0
    local v = 1 - c
    local key = ("%d/%s/%s"):format(c, tostring(o.csword), tostring(o.prekey))
    E.cache = E.cache or {}
    if E.cache[key] then lab.load(E.cache[key]) else
      lab.reset()
      if o.csword == false then lab.place(c, { sword = false }) end
      if o.pre then o.pre() end
      lab.kill(v)
      lab.run(118, nil, nil, { log = false })
      E.cache[key] = lab.save()
    end
    lab.place(c, { x = o.lx, y = o.cy, facing = o.cface or 1, vx = o.cvx or 0, vy = o.cvy })
    if o.cy then lab.place(c, { x = o.lx, y = o.cy, facing = o.cface or 1, vx = o.cvx or 0, vy = o.cvy or 0 }) end
    lab.run(1, nil, nil, { log = false })
    if o.seed then E.setseed(o.seed) end
    local res = {}
    local st = {}
    local maxr = o.maxr or 70
    local rt
    local function pin(i)
      return function(t, lab)
        local r = t - 1
        local me, ot = lab.p(i), lab.p(1 - i)
        if i == c then return o.cpol(r, me, ot, st) end
        if o.vpol then return o.vpol(r, me, ot) end
      end
    end
    local in0, in1 = pin(0), pin(1)
    lab.run(maxr + 1, in0, in1, { log = false, each = function(t)
      local r = t - 1
      local pv = lab.p(v)
      if not rt and not pv.dead then
        rt = t; res.spot = pv.x; res.app = r
        if o.vsword == false then lab.poke(v, 0x11, "u8", 1) end
      end
      if rt then
        if not res.land and pv.grounded then res.land = r end
        if not res.vul and E.inv(v) == 0 then res.vul = r end
        if not res.kill and pv.dead then res.kill = r end
      end
      if not res.cdead and lab.p(c).dead then res.cdead = r end
    end, stop = function(t) return (res.kill or res.cdead) and true or false end })
    return res
  end

  -- code a list of results (one per spot) into one char
  function E.code(list)
    local k, d, n = 0, 0, #list
    for _, r in ipairs(list) do
      if r.kill and r.cdead and r.kill == r.cdead then d = d + 1; k = k + 1
      elseif r.kill and (not r.cdead or r.kill < r.cdead) then k = k + 1
      elseif r.cdead then d = d + 1 end
    end
    if k == n and d == 0 then return "K" end
    if d == n and k == 0 then return "X" end
    if k > 0 and d == 0 then return "k" end
    if d > 0 and k == 0 then return "x" end
    if k > 0 and d > 0 then return "T" end
    return "."
  end
  return E
end
