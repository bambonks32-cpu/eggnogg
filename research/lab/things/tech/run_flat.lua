-- run every flat-ground demo: tools/lab/run.sh .../tech/run_flat.lua 4  (with ENV=flat)
return function(lab)
  for _, n in ipairs({ "ground_throw", "air_throw", "throw_feint", "ground_lob", "guard_block", "jump_reflect", "rearm_double", "respawn_immune", "ref1_far_lob" }) do
    local f = lab.include(n); f(lab)
  end
end
