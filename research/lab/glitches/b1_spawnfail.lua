-- b1: tile table, arena tile ids, and respawn when find_good_spot finds no floor (tile id 2)
return function(lab)
  local C = lab.include("common")
  local n = lab.note
  lab.section("tile table")
  for id = 0, 31 do
    local a = 0x55AB44 + id * 0x2C
    local b = {}
    for k = 0, 15 do b[#b + 1] = ("%02x"):format(lab.peek(a + k, 0, "u8")) end
    n(("id %2d: %s"):format(id, table.concat(b, " ")))
  end
  lab.section("arena centre ids")
  C.dumproom(lab, 1); C.dumproom(lab, 2)
  n(("leader=%s"):format(tostring(lab.leader())))
  -- scenario builder: centre room. floor row 9. kind per column: 'F' floor id2 (rows 10-11 wall), 'P' pit (all empty), 'W' wall-top id1 floor
  local function build(spec)
    C.rbox(1, 0, 32, 2, 8, 20)               -- clear rows 2..8
    for c = 0, 32 do
      local k = spec:sub(c + 1, c + 1)
      if k == "P" then C.rbox(1, c, c, 9, 11, 20)
      elseif k == "W" then C.rt(1, c, 9, 1)
      elseif k == "B" then C.rbox(1, c, c, 2, 8, 1); C.rt(1, c, 9, 1)  -- tall wall column rows 2..9
      elseif k == "b" then C.rt(1, c, 5, 2); C.rbox(1, c, c, 9, 11, 20) -- floating block at row 5 over pit
      else C.rt(1, c, 9, 2) end
    end
  end
  -- leader col lc (centre room col), run kill/respawn loop for T ticks
  local function trial(name, spec, lc, T, p1in, seed)
    lab.reset()
    build(spec)
    lab.place(0, { x = C.cx(1, lc), y = 143.85, facing = 1 })
    lab.place(1, { x = C.cx(1, lc) + 40, y = 143.85, facing = -1 })
    lab.run(3, nil, nil, { log = false })
    if seed then mod.game.set_rng_seed(seed) end
    lab.kill(1)
    local ups = {}
    local ev = C.watch(lab, T, nil, p1in, { each = function(t, L)
      local p = L.p(1)
      if not p.dead and (#ups == 0 or ups[#ups].done) then end
    end })
    local deaths, upl = 0, {}
    for _, e in ipairs(ev) do
      if e.i == 1 and e.dead then deaths = deaths + 1 end
      if e.i == 1 and not e.dead then upl[#upl + 1] = ("%.0f,%.0f"):format(e.x, e.y) end
    end
    local p1 = lab.p(1)
    n(("%s lc%d: p1 deaths %d in %d ticks, ups at [%s]; end p1 %.1f,%.1f dead=%s st=%s solid=%s; p0 dead=%s leader=%s"):format(
      name, lc, deaths, T, table.concat(upl, " "), p1.x, p1.y, tostring(p1.dead), C.st(lab, 1), tostring(lab.solid(p1.x, p1.y)),
      tostring(lab.p(0).dead), tostring(lab.leader())))
    return ev
  end
  lab.section("S1 pit everywhere except a 3-col island")
  --            0         1         2         3
  --            012345678901234567890123456789012
  local isl = "PPPPPPPPPPPPPPFFFPPPPPPPPPPPPPPPP"
  trial("island15", isl, 15, 1000)
  trial("island15 p1 holds left", isl, 15, 1000, "left")
  trial("island15 p1 holds right", isl, 15, 1000, "right")
  lab.section("S1b floor behind beyond 48px (cols 0-9 floor)")
  trial("floorbehind", "FFFFFFFFFFPPPPFFFPPPPPPPPPPPPPPPP", 15, 1000)
  trial("floorbehind2", "FFFFFFFFFFFFPPFFFPPPPPPPPPPPPPPPP", 15, 1000)
  lab.section("S2 wall-type floor (id1) everywhere except island")
  trial("idwall", "WWWWWWWWWWWWWWFFFWWWWWWWWWWWWWWWW", 15, 400)
  lab.section("S3 fail spot inside a tall wall")
  for lc = 12, 18 do
    local s = {}
    for c = 0, 32 do s[c + 1] = "W" end
    s[lc] = "F"; s[lc + 1] = "F"; s[lc + 2] = "F"
    for c = lc - 4, lc - 2 do s[c + 1] = "B" end
    trial("wallbehind", table.concat(s), lc, 400)
  end
  lab.section("S4 seeds: island, where does p1 appear")
  local cnt = {}
  for sd = 1, 60 do
    lab.reset(); build(isl)
    lab.place(0, { x = C.cx(1, 15), y = 143.85, facing = 1 }); lab.place(1, { x = C.cx(1, 15) + 40, y = 143.85 })
    lab.run(3, nil, nil, { log = false })
    lab.kill(1)
    lab.run(118, nil, nil, { log = false })
    mod.game.set_rng_seed(sd * 7919)
    local seen
    lab.run(5, nil, nil, { log = false, each = function(t, L) local p = L.p(1) if not seen and not p.dead then seen = ("%.0f,%.0f"):format(p.x, p.y) end end })
    cnt[seen or "none"] = (cnt[seen or "none"] or 0) + 1
  end
  local l = {} for k, v in pairs(cnt) do l[#l + 1] = k .. "=" .. v end
  n("island spawn spots: " .. table.concat(l, " "))
end
