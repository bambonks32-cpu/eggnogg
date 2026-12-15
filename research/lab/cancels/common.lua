-- Cancel-matrix framework (agent: action cancel matrix, instance 15)
local C = {}
local bit = require("bit")
local LET = {
  [0x428550] = "s", [0x428ab0] = "r", [0x428f80] = "j", [0x4262b0] = "d",
  [0x41e4a0] = "p", [0x424680] = "k", [0x4272f0] = "b", [0x427000] = "t",
  [0x427ca0] = "n", [0x41f5f0] = "X", [0x421d50] = "e", [0x41dea0] = "z",
}
C.LET = LET
local lab
function C.init(l) lab = l; C.lab = l end
local A, J, R, Lf, D, U = 0x01, 0x02, 0x04, 0x08, 0x10, 0x20
C.M = { attack = A, jump = J, right = R, left = Lf, down = D, up = U }
local DIRS = R + Lf + D + U

function C.fn(i) return lab.peek(i, 0x158, "u32") end
function C.let(i)
  local v = C.fn(i)
  return LET[v] or "?"
end
function C.dead(i) return lab.peek(i, 0x18, "i32") ~= 0 or C.let(i) == "X" end
function C.freeze() return lab.peek(0x542070, 0, "i32") end

-- one tick sample of player i (and the opponent)
local function sample(pi)
  local oi = 1 - pi
  local l = C.let(pi)
  local sub = lab.peek(pi, 0x88, "u8")
  if l == "d" and sub == 1 then l = "l" elseif l == "d" and sub == 2 then l = "q" end
  return {
    l = l, tm = lab.peek(pi, 0x8C, "u32"),
    x = lab.peek(pi, 0x24, "f32"), y = lab.peek(pi, 0x28, "f32"),
    vx = lab.peek(pi, 0x34, "f32"), vy = lab.peek(pi, 0x38, "f32"),
    sub = lab.peek(pi, 0x88, "u8"), g = lab.peek(pi, 0xC0, "f32"),
    sw = lab.peek(pi, 0x11, "u8"), f = lab.peek(pi, 0x98, "i8"),
    ol = C.let(oi), ox = lab.peek(oi, 0x24, "f32"), od = C.dead(oi) and 1 or 0,
    jb = lab.peek(pi, 0xA0, "u8"), ab = lab.peek(pi, 0xA1, "u8"),
  }
end
C.sample = sample

-- inputs B, defined relative to facing. Each returns mask for trial tick u (1..)
-- and a flag "replaces directions" / "replaces everything".
function C.inputs(face)
  local F = face >= 0 and R or Lf
  local Bk = face >= 0 and Lf or R
  local function tap(m) return function(u) return u == 1 and m or 0 end end
  local function hold(m, n) return function(u) return u <= n and m or 0 end end
  local function dirtap(d, m) return function(u) return d + (u == 1 and m or 0) end end
  return {
    { "a1", hold(A, 1) }, { "a3", hold(A, 3) }, { "a8", hold(A, 8) }, { "a20", hold(A, 20) },
    { "j1", hold(J, 1) }, { "j10", hold(J, 10) }, { "ja", hold(J + A, 1) },
    { "u", function() return U end, "dir" }, { "d", function() return D end, "dir" },
    { "f", function() return F end, "dir" }, { "b", function() return Bk end, "dir" },
    { "fj", dirtap(F, J), "dir" }, { "bj", dirtap(Bk, J), "dir" }, { "uj", dirtap(U, J), "dir" },
    { "dj", dirtap(D, J), "dir" }, { "fa", dirtap(F, A), "dir" }, { "ba", dirtap(Bk, A), "dir" },
    { "ua", dirtap(U, A), "dir" }, { "da", dirtap(D, A), "dir" },
    { "fdj", dirtap(F + D, J), "dir" }, { "bdj", dirtap(Bk + D, J), "dir" },
    { "lr", function() return R + Lf end, "dir" }, { "ud", function() return U + D end, "dir" },
    { "rel", function() return 0 end, "all" },
  }
end

local function merge(basem, bm, mode)
  if mode == "all" then return bm end
  if mode == "dir" then return bit.bor(bit.band(basem, bit.bnot(DIRS)), bm) end
  return bit.bor(basem, bm)
end

local EPS = 1e-3
-- compare trial sample s to baseline sample b; returns code char or nil
local function diff(s, b)
  if s.l ~= b.l then return s.l end
  if s.tm < b.tm then return s.l:upper() end   -- same state entered again
  if s.sub ~= b.sub then return "c" end
  if s.sw ~= b.sw then return "w" end
  if math.abs(s.x - b.x) > EPS or math.abs(s.y - b.y) > EPS or math.abs(s.vx - b.vx) > EPS or math.abs(s.vy - b.vy) > EPS then return "v" end
  if s.f ~= b.f then return "f" end
  if s.ol ~= b.ol or s.od ~= b.od or math.abs(s.ox - b.ox) > EPS then return "o" end
  if math.abs(s.g - b.g) > 0.01 then return "g" end
  return nil
end
C.diff = diff
local STATEISH = { v = false, f = false, o = false, g = false }

-- spec: name, setup(lab) (puts the game right before tick 1 of the action),
-- base(t) -> mask for player pi at action tick t, in1(t) -> opponent mask,
-- N rows (action ticks), post ticks per trial, pi player index, face facing.
function C.matrix(spec)
  local pi = spec.pi or 0
  local post = spec.post or 40
  local N = spec.N
  spec.setup(lab)
  local face = spec.face or lab.peek(pi, 0x98, "i8")
  local base = spec.base or function() return 0 end
  local in1 = spec.in1
  local blobs, btr = {}, {}
  local total = N + post + 2
  blobs[1] = lab.save()
  local function inputs_at(m_self, t)
    local o = in1 and in1(t) or 0
    if pi == 0 then return m_self, o else return o, m_self end
  end
  lab.run(total, function(t) local a, _ = inputs_at(base(t), t); return a end,
    function(t) local _, b = inputs_at(base(t), t); return b end,
    { log = false, each = function(t)
      btr[t] = sample(pi)
      if t < N then blobs[t + 1] = lab.save() end
    end })
  -- baseline summary
  local segs, cur, st = {}, nil, 1
  for t = 1, total do
    local key = btr[t].l .. (btr[t].sub ~= 0 and tostring(btr[t].sub) or "")
    if key ~= cur then
      if cur then segs[#segs + 1] = ("%s%d-%d"):format(cur, st, t - 1) end
      cur, st = key, t
    end
  end
  segs[#segs + 1] = ("%s%d-%d"):format(cur, st, total)
  lab.note(("M %s | baseline: %s"):format(spec.name, table.concat(segs, " ")))
  if spec.baseline_extra then spec.baseline_extra(btr) end
  local B = C.inputs(face)
  if spec.cols then
    local keep = {}
    for _, b in ipairs(B) do for _, c in ipairs(spec.cols) do if b[1] == c then keep[#keep + 1] = b end end end
    B = keep
  end
  local cells = {}
  local paths = {}
  local K0 = spec.from or 1
  for k = 1, K0 - 1 do cells[k] = {}; paths[k] = {}; for bi = 1, #B do cells[k][bi] = "-"; paths[k][bi] = "" end end
  for k = K0, N do
    cells[k] = {}
    for bi, b in ipairs(B) do
      lab.load(blobs[k])
      local code, firstv, path, lastl = nil, nil, {}, nil
      local n = post
      lab.run(n, function(u)
          local t = k + u - 1
          local m = merge(base(t), b[2](u), b[3])
          if pi == 0 then return m end
          return in1 and in1(t) or 0
        end,
        function(u)
          local t = k + u - 1
          if pi == 1 then return merge(base(t), b[2](u), b[3]) end
          return in1 and in1(t) or 0
        end,
        { log = false, each = function(u)
          local t = k + u - 1
          local s = sample(pi)
          if code and s.l ~= lastl and #path < 5 then path[#path + 1] = s.l; lastl = s.l end
          if code then return end
          local d = diff(s, btr[t])
          if d then
            if STATEISH[d] == nil then code = d .. t; path[1] = s.l; lastl = s.l
            elseif not firstv then firstv = d .. t end
          end
        end })
      cells[k][bi] = code or firstv or "."
      paths = paths or {}
      paths[k] = paths[k] or {}
      paths[k][bi] = table.concat(path, ">")
    end
  end
  -- table
  local hdr = { ("%-4s"):format("tk") }
  for _, b in ipairs(B) do hdr[#hdr + 1] = ("%-5s"):format(b[1]) end
  lab.note("T " .. spec.name .. " " .. table.concat(hdr, ""))
  for k = K0, N do
    local row = { ("%-4d"):format(k) }
    for bi = 1, #B do row[#row + 1] = ("%-5s"):format(cells[k][bi]) end
    lab.note("T " .. spec.name .. " " .. table.concat(row, ""))
  end
  -- compressed: per column, runs of rows with the same letter and either same abs tick or same delay
  for bi, b in ipairs(B) do
    local parts, r0 = {}, 1
    local function key(k)
      local c = cells[k][bi]
      if c == "." then return ".", nil, nil end
      local l, n = c:match("^(%a)(%d+)$")
      return l, tonumber(n), tonumber(n) - k
    end
    local function desc(a, z)
      local l, n, d = key(a)
      local _, n2 = key(z)
      if l == "." then return ("%d-%d:."):format(a, z) end
      if a == z or n == n2 then return ("%d-%d:%s@%d"):format(a, z, l, n) end
      return ("%d-%d:%s+%d"):format(a, z, l, d)
    end
    local k = K0
    while k <= N do
      local l, n, d = key(k)
      local z = k
      local mode
      while z + 1 <= N do
        local l2, n2, d2 = key(z + 1)
        if l2 ~= l then break end
        if l == "." then z = z + 1
        else
          local m = (n2 == n) and "abs" or ((d2 == d) and "rel" or nil)
          if m == nil or (mode and m ~= mode) then break end
          mode = m; z = z + 1
        end
      end
      local pth = paths[k][bi]
      parts[#parts + 1] = desc(k, z) .. ((pth ~= "" and pth:find(">")) and ("[" .. pth .. "]") or "")
      k = z + 1
    end
    lab.note(("K %s %s: %s"):format(spec.name, b[1], table.concat(parts, " ")))
  end
  return cells, btr
end

-- helpers to put players somewhere
function C.place2(x0, f0, s0, x1, f1, s1, settle)
  lab.reset()
  lab.place(0, { x = x0, facing = f0, sword = s0 })
  lab.place(1, { x = x1, facing = f1, sword = s1 })
  lab.run(settle or 20, nil, nil, { log = false })
end

-- run n ticks with input source for player 0 (and 1), quietly
function C.go(n, in0, in1) lab.run(n, in0, in1, { log = false }) end

function C.S(name, N, setup, base, in1, extra)
  local s = { name = name, N = N, setup = setup, base = base or function() return 0 end, in1 = in1 }
  for k, v in pairs(extra or {}) do s[k] = v end
  return C.matrix(s)
end
-- run until cond() or max ticks with input src for p0; returns ticks run
function C.until_(max, src, cond)
  return lab.run(max, src, nil, { log = false, stop = function() return cond() end })
end
return C
