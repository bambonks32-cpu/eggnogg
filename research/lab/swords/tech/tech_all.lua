return function(lab)
  for _, n in ipairs({ "t01_guard_switch", "t02_stab_max_range", "t03_stab_chain", "t04_fleche_tap", "t05_press_disarm", "t06_reversal",
    "t07_punish_offbalance_low", "t08_mid_skewer", "t09_whiff_punish", "t10_round_start_fleche", "t11_left_wins_updown" }) do
    lab.section(n); lab.include(n)(lab)
  end
end
