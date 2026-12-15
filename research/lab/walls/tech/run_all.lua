-- Runs every demo once. MAP=<scratch>/lab/walls/maps/blankarmed tools/lab/run.sh run_all.lua <inst>
return function(lab)
  local names = { "wall_jump", "contactless_wj", "ledge_kick", "flat_kick", "sticky_hang", "wall_slide", "cling_kick", "air_reset",
    "stab_recoil", "facing_toward_opp", "apex_climb", "pit_recovery", "ceiling_bonk", "guard_hop", "wj_air_stab", "endless_climb",
    "ref_step_up", "ref_tower", "ref_chimney" }
  local ok = 0
  for _, n in ipairs(names) do
    local f = lab.include(n)
    local good, res = pcall(f, lab)
    if not good then lab.note("DEMO " .. n .. ": ERROR " .. tostring(res)) elseif res then ok = ok + 1 end
  end
  for _, n in ipairs({ "endless_climb", "ref_chimney" }) do lab.note("(opponent on the right:)"); lab.include(n)(lab, "R") end
  lab.note(("DEMOS %d of %d OK"):format(ok, #names))
end
