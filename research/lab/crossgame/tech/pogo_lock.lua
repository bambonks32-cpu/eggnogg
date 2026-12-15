-- ENV=flat. Pogo lock: standing still on top of the opponent's head keeps re-squashing it. XG-UNA-1
return function(lab)
  lab.reset()
  lab.place(1, { x = 790, facing = -1, sword = true }); lab.run(5, nil, nil, { log = false })
  lab.place(0, { x = 790, y = 100, facing = -1, sword = true })
  local n, was = 0, false
  lab.run(300, nil, nil, { log = false, each = function()
    local s = lab.peek(1, 0x158, "u32") == 0x4262b0 and lab.peek(1, 0x88, "u8") == 2
    if s and not was then n = n + 1 end; was = s end })
  lab.note(("pogo_lock: %d squashes in 300 ticks -> %s"):format(n, n >= 10 and "WORKS" or "FAILED"))
end
