-- ENV=flat. Squash-break: a squashed (head-bounced) armed player cannot block a stab. XG-UNA-1
return function(lab)
  local function trial(squash)
    lab.reset()
    lab.place(0, { x = 780, facing = 1, sword = true }); lab.place(1, { x = 804, facing = -1, sword = true })
    lab.run(25, nil, nil, { log = false })
    if squash then lab.poke(1, 0x84, "u32", bit.bor(lab.peek(1, 0x84, "u32"), 0x80)) end  -- the head-bump event
    lab.run(60, { { 7, 7, "attack" } }, nil, { log = false, events = "quiet" })
    return lab.find_event("p1", "st", 8) ~= nil
  end
  local a, b = trial(true), trial(false)
  lab.note(("squash_break: squashed victim killed=%s, normal victim killed=%s -> %s"):format(tostring(a), tostring(b), (a and not b) and "WORKS" or "FAILED"))
end
