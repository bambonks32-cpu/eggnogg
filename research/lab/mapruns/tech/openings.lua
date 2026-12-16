-- Opening groups (tick 1 = first live tick)
return {
  throw = { t = 1, name = "open_throw", parts = { { 0, "right", 1 }, { 1, "right+attack", 18 } } },
  fleche = { t = 1, name = "open_fleche", parts = { { 0, "right+up", 7 }, { 7, "right+up+attack", 1 }, { 8, "right+up", 22 } } },
  throwd = { t = 1, name = "open_throwd", parts = { { 0, "right+down", 21 }, { 21, "right+down+attack", 18 } } },
  m1punch = { t = 24, name = "open_m1punch", parts = { { 0, "right+attack", 1 } } },
  slide = { t = 1, name = "open_slide", parts = { { 0, "right+down+jump", 1 } } },
  m3idle = { t = 1, name = "open_m3idle", parts = { { 0, "right", 41 }, { 41, "left", 4 }, { 45, "left+attack", 10 }, { 55, "left+attack+down", 5 } } },
  m3cpu = { t = 1, name = "open_m3cpu", parts = { { 0, "right", 45 }, { 45, "left+attack", 13 }, { 58, "left+attack+down", 2 } } },
  m2idle = { t = 1, name = "open_m2idle", parts = { { 0, "right", 41 }, { 41, "left", 14 }, { 55, "left+attack", 10 }, { 65, "left+attack+down", 5 } } },
  fswnd = { t = 1, name = "open_fswnd", parts = { { 0, "right", 7 }, { 7, "right+attack", 1 }, { 8, "right", 1 }, { 9, "right+down", 17 } } },
  throwd3 = { t = 1, name = "open_throwd3", parts = { { 0, "right", 17 }, { 17, "right+attack", 12 }, { 29, "right+attack+down", 6 } } },
  m1idle = { t = 1, name = "open_m1idle", parts = { { 24, "right+attack", 1 }, { 57, "right+jump", 1 }, { 95, "right+jump", 1 }, { 129, "right+jump", 1 } } },
  m1cpu = { t = 1, name = "open_m1cpu", parts = { { 55, "right+jump", 1 }, { 93, "right+jump", 1 }, { 127, "right+jump", 1 } } },
  m1terr = { t = 1, name = "open_m1terr", parts = { { 47, "right+jump", 1 }, { 75, "right+jump", 1 }, { 99, "right+jump", 1 } } },
}
