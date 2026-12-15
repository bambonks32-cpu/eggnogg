-- runs the demos that work on ENV=flat
return function(lab)
  for _, n in ipairs({ "t01_two_spot", "t02_behind_camp", "t03_seed_pick", "t04_backoff_punish", "t05_mirror_escape", "t07_armed_limit", "t09_countdown_hold", "t11_throw_camp" }) do
    lab.section(n)
    local f = lab.include(n)
    f(lab)
  end
end
