-- runs every aerial demo once; demos that need another map print SKIPPED.
return function(lab)
  local names = { "d01_air_fleche", "d02_air_kick_disarm", "d03_kick_hop", "d04_passive_blade", "d05_head_bounce", "d06_pogo", "d07_high_guard_antiair", "d08_earlier_jumper", "d09_kick_dive", "d10_bounce_resets_wj", "d11_head_step_climb", "d12_mid_air_bounce", "d13_kick_ringout", "d14_kick_onto_mine", "d15_cling_throw", "d16_kick_loop", "d17_air_steal", "d18_empty_jump_low", "d19_landing_stab", "d20_air_crossup", "d21_low_roof_tip", "d22_shaft_double_kick", "d23_bounce_invulnerable", "d24_late_jump_throw" }
  local ffi = require("ffi")
  local mct = ffi.cast("uint8_t*(__cdecl*)(float,float)", 0x434b30)
  local fl = lab.floor_y(792, 0)
  local blank = fl and fl > 300
  local t = mct(680, 152); t = t ~= nil and t[0] or -1
  if not blank then names = (t == 20) and { "d13_kick_ringout" } or ((t == 6) and { "d14_kick_onto_mine" } or names) end
  if blank then local k = {}; for _, n in ipairs(names) do if n ~= "d13_kick_ringout" and n ~= "d14_kick_onto_mine" then k[#k + 1] = n end end; names = k end
  local ok, n = 0, 0
  for _, name in ipairs(names) do
    local f = lab.include(name)
    local good, res = pcall(f, lab)
    if not good then lab.note("DEMO " .. name .. ": ERROR " .. tostring(res)); n = n + 1
    elseif res ~= nil then n = n + 1; if res then ok = ok + 1 end end
  end
  lab.note(("DEMOS %d of %d WORK"):format(ok, n))
end
