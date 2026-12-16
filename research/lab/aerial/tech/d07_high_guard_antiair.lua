-- WORKS 07: an armed jump-in fleche (gap 50, tick 19) against a held high guard is blocked; nobody dies. (2.5)
return function(lab)
  local D = lab.include("dlib")
  D.pair(lab, 750, 50, true, true, "up")
  local blk = false
  D.run(lab, 70, function(t) local s = t <= 36 and "right" or ""; if t == 1 then s = s .. "+jump" end; if t == 19 then s = s .. "+attack" end; return s end, "up",
    function() if bit.band(lab.peek(0, 0x80, "u32"), 8) ~= 0 or bit.band(lab.peek(1, 0x80, "u32"), 8) ~= 0 then blk = true end end)
  return D.ok(lab, 7, "high guard anti-air", blk and not D.dead(lab, 0) and not D.dead(lab, 1), "blocked=" .. tostring(blk))
end
