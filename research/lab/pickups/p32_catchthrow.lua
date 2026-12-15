-- catching the opponent's throw: P1 throws at unarmed P0
return function(lab)
  local C = lab.include("common")
  local F = C.F
  local P0X = 600
  local bases = {}
  local function base(D, p0armed)
    C.reset(lab)
    lab.place(0, { x = P0X, sword = p0armed or false, facing = 1 })
    lab.place(1, { x = P0X + D, sword = true, facing = -1 })
    C.q(lab, 12)
    return lab.save()
  end
  local AIMS = { neutral = "", up = "up", down = "down" }
  local function p1spec(aim)
    local a = AIMS[aim]
    local s = { { 1, 17, "left" }, { 2, 25, "attack" } }
    if a ~= "" then s[#s + 1] = { 1, 30, a } end
    return s
  end
  -- recon: release tick, sword path
  lab.section("throw recon")
  for _, D in ipairs({ 100, 150, 200, 300 }) do
    local S = base(D)
    bases[D] = S
    for _, aim in ipairs({ "neutral", "up", "down" }) do
      lab.load(S)
      local rel, path, p0dead, seen = nil, {}, nil, {}
      for _, s in ipairs(C.swords(lab)) do seen[s.ptr] = true end
      local ptr
      lab.run(120, nil, p1spec(aim), { log = false, each = function(t, lab)
        if not ptr then for _, s in ipairs(C.swords(lab)) do if not seen[s.ptr] then ptr = s.ptr; rel = t end end end
        if ptr and lab.peek(ptr, 0, "u8") ~= 0 and (t - rel) % 3 == 0 and #path < 30 then
          local s = C.sread(lab, ptr)
          path[#path + 1] = F("%d:%.0f,%.0f", t, s.x, s.y)
        end
        if lab.p(0).dead and not p0dead then p0dead = t end
      end })
      lab.note(F("D %d aim %s: release tick %s, p0 dead at %s | path %s", D, aim, tostring(rel), tostring(p0dead), table.concat(path, " ")))
    end
  end

  -- sweep P0 responses
  local MODES = {
    jump = function(k) return { { k, k, "jump" } } end,
    jump_toward = function(k) return { { k, k, "jump" }, { k, k + 60, "right" } } end,
    jump_away = function(k) return { { k, k, "jump" }, { k, k + 60, "left" } } end,
    duck = function(k) return { { k, k + 60, "down" }, { k, k, "jump" } } end,
    walk_jump = function(k) return { { 1, 200, "right" }, { k, k, "jump" } } end,
  }
  local MORDER = { "jump", "jump_toward", "jump_away", "duck", "walk_jump" }
  local function outcome(S, aim, mode, k)
    lab.load(S)
    local res = "."
    local when
    lab.run(110, MODES[mode](k), p1spec(aim), { log = false, stop = function(t, lab)
      local p0 = lab.p(0)
      if p0.dead then res = "D"; when = t; return true end
      if p0.sword then res = "C"; when = t; return true end
      if lab.p(1).dead then res = "T"; when = t; return true end
    end })
    return res, when
  end
  for _, D in ipairs({ 100, 150, 200, 300 }) do
    local S = bases[D]
    for _, aim in ipairs({ "neutral", "up", "down" }) do
      lab.section(F("catch D=%d aim=%s", D, aim))
      local base_res, base_t = outcome(S, aim, "jump", 999)
      lab.note(F("no response: %s at %s", base_res, tostring(base_t)))
      for _, mode in ipairs(MORDER) do
        local s, first, last, ct = {}, nil, nil, {}
        for k = 1, 70 do
          local r, w = outcome(S, aim, mode, k)
          s[#s + 1] = r
          if r == "C" then first = first or k; last = k; ct[#ct + 1] = w end
        end
        local runs, i = {}, 1
        while i <= #s do
          if s[i] == "C" then local j = i; while j < #s and s[j + 1] == "C" do j = j + 1 end
            runs[#runs + 1] = F("k%d-%d(rel%+d..%+d)", i, j, i - 17, j - 17); i = j + 1 else i = i + 1 end
        end
        lab.note(F("%-11s k=1..70: %s | catch windows %s", mode, table.concat(s), #runs > 0 and table.concat(runs, " ") or "none"))
      end
    end
  end
end
