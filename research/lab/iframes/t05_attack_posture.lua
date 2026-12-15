-- ENV=flat. Attack x posture table. Victim p1 is prepared in a posture (blob), attacker p0
-- placed relative to the victim and performs an attack; sweep of the free parameter.
return function(lab)
  local C = lab.include("common"); C.init(lab)
  local VX = 850            -- victim x when preparing (open floor of centre room)

  -- victim postures: prep(inputs over prep ticks), hold = inputs during the test
  local V = {
    { "stand A mid", true, nil, 12, nil },
    { "stand A high", true, "up", 12, "up" },
    { "stand A low", true, "down", 12, "down" },
    { "stand U", false, nil, 12, nil },
    { "duck A", true, { { 1, 30, "down" }, { 1, 1, "jump" } }, 8, "down" },
    { "duck U", false, { { 1, 30, "down" }, { 1, 1, "jump" } }, 8, "down" },
    { "slide A", true, { { 1, 40, "left" }, { 21, 40, "down" }, { 21, 21, "jump" } }, 23, "left+down", 80 },
    { "slide U", false, { { 1, 40, "left" }, { 21, 40, "down" }, { 21, 21, "jump" } }, 23, "left+down", 80 },
    { "crawl U", false, { { 1, 200, "left" }, { 21, 200, "down" }, { 21, 21, "jump" } }, 150, "left+down", 150 },
    { "rise A t4", true, { { 1, 1, "jump" } }, 4, nil },
    { "apex A t16", true, { { 1, 1, "jump" } }, 16, nil },
    { "fall A t26", true, { { 1, 1, "jump" } }, 26, nil },
    { "rise U t4", false, { { 1, 1, "jump" } }, 4, nil },
    { "fall U t26", false, { { 1, 1, "jump" } }, 26, nil },
    { "run A", true, "left", 20, "left", 60 },
    { "run U", false, "left", 20, "left", 60 },
  }
  -- attacks: armed?, start gap list, input builder(param) , run ticks, aim prep
  local function seq(...) return { ... } end
  local A = {
    { "stab mid", true, lab.range(8, 46, 2), function(g) return { { 1, 1, "attack" } } end, nil },
    { "stab high", true, lab.range(8, 46, 2), function(g) return { { 1, 60, "up" }, { 7, 7, "attack" } } end, "up" },
    { "stab low", true, lab.range(8, 46, 2), function(g) return { { 1, 60, "down" }, { 7, 7, "attack" } } end, "down" },
    { "fleche", true, lab.range(1, 40, 2), function(d) return { { 1, 80, "right" }, { d, d, "attack" } } end, nil, 110 },
    { "throw mid", true, lab.range(1, 40, 2), function(d) return { { 1, 80, "right" }, { d, d + 25, "attack" } } end, nil, 150 },
    { "throw up", true, lab.range(1, 40, 2), function(d) return { { 1, 80, "right" }, { 1, 80, "up" }, { d, d + 25, "attack" } } end, nil, 150 },
    { "throw down", true, lab.range(1, 40, 2), function(d) return { { 1, 80, "right" }, { 1, 80, "down" }, { d, d + 25, "attack" } } end, nil, 150 },
    { "run in", true, { 0 }, function(d) return "right" end, nil, 110 },
    { "jump stab", true, lab.range(1, 30, 1), function(d) return { { 1, 1, "jump" }, { 1, 80, "right" }, { d, d, "attack" } } end, nil, 60 },
    { "punch", false, lab.range(4, 30, 2), function(g) return { { 1, 1, "attack" } } end, nil },
    { "kick", false, lab.range(16, 50, 2), function(g) return { { 1, 1, "attack" } } end, nil },
    { "run kick", false, lab.range(1, 40, 2), function(d) return { { 1, 80, "right" }, { d, d, "attack" } } end, nil, 110 },
  }

  local blobs = {}
  for vi, v in ipairs(V) do
    lab.reset()
    C.put(0, 560, 1, true)                 -- p0 parked far left
    C.put(1, VX + (v[6] or 0), -1, v[2])
    lab.run(10, nil, nil, { log = false })
    lab.run(v[4], nil, v[3], { log = false })
    local p = lab.p(1)
    lab.note(("VICTIM %s: st%d sp%d x%.1f y%.1f vx%.2f vy%.2f sword %s"):format(v[1], p.state, p.sprite, p.x, p.y, p.vx, p.vy, tostring(p.sword)))
    blobs[vi] = lab.save()
  end

  local rows, cols = {}, {}
  for _, a in ipairs(A) do rows[#rows + 1] = a[1] end
  for _, v in ipairs(V) do cols[#cols + 1] = v[1] end

  lab.table("attack (rows) x victim posture (cols): K=victim deaths/trials, R=attacker deaths", rows, cols,
    function(r, c, ri, ci)
      local a, v = A[ri], V[ci]
      local k, rr, n, kmin, kmax = 0, 0, 0, nil, nil
      local detail = {}
      for _, par in ipairs(a[3]) do
        lab.load(blobs[ci])
        local p1 = lab.p(1)
        local start = a[6] or par
        local ax = p1.x - start
        lab.place(0, { x = ax, y = (lab.floor_y(ax, p1.y - 30) or 143.85) - 0.15, facing = 1, sword = a[2] })
        if a[2] == false then lab.poke(0, 0x11, "u8", 1) end
        -- aim prep for p0: hold aim 8 ticks while victim keeps its posture?  we instead pre-set by the inputs
        local res = C.trial(70, a[4](par), v[5])
        n = n + 1
        local cell = C.cell(res)
        if res.d[1] and not res.d[0] then k = k + 1; kmin = kmin or par; kmax = par end
        if res.d[0] then rr = rr + 1 end
        detail[#detail + 1] = cell
      end
      lab.note(("CELL %s vs %s: K%d/%d R%d par(K) %s..%s | %s"):format(a[1], v[1], k, n, rr, tostring(kmin), tostring(kmax), table.concat(detail, " ")))
      return ("K%d/%d R%d"):format(k, n, rr)
    end)
end
