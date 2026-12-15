-- t03 choose the spawn spot from a mod (arena): real stab kill, the seed set before tick D+126 (D = first tick the victim is dead)
-- decides; d = 16*(4 + 2*r3/65535) with r3 the 3rd mrand output; x = 16*floor((L+d)/16)+8.
return function(lab)
  local E = lab.include("camp")(lab)
  local okall = true
  for _, want in ipairs({ 72, 88 }) do
    lab.reset()
    lab.place(0, { x = 772, facing = 1, sword = true })
    lab.place(1, { x = 798, facing = -1, sword = false })
    lab.run(4, nil, nil, { log = false })
    local D, R, seed
    lab.run(300, { { 1, 1, "attack" } }, nil, { log = false, each = function(t)
      if not D and lab.p(1).dead then D = t end
      if D and t + 1 == D + 126 then
        local L = lab.p(0).x   -- the leader stands still from here on
        local Lb = 16 * math.floor(L / 16)
        local target = 16 * math.floor((L + want) / 16) + 8
        seed = E.seeds_for(L, target, 1)[1]
        E.setseed(seed)
      else
        E.setseed((t * 1103515245 + 4242) % 4294967296)   -- arbitrary per-tick seeds, as a mod would set
      end
      if D and not R and not lab.p(1).dead then R = t end
    end, stop = function() return R ~= nil end })
    local L, x = lab.p(0).x, lab.p(1).x
    local target = 16 * math.floor((L + want) / 16) + 8
    lab.note(("t03 want ~+%d: D=%d R=%d (R-D=%d) leader %.2f spawn %.0f target %d seed %u"):format(want, D, R, R - D, L, x, target, seed or 0))
    if x ~= target or R - D ~= 126 then okall = false end
  end
  lab.note("t03 seed pick " .. (okall and "WORKS" or "FAILED"))
end
