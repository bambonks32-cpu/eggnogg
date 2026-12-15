return function(lab)
  for id = 0, 32 do
    local b = {}
    for k = 0, 11 do b[#b+1] = ("%02x"):format(lab.peek(0x55ab44 + id * 0x2c + k, 0, "u8")) end
    lab.note(("tile %2d (0x%02x): %s"):format(id, id, table.concat(b, " ")))
  end
end
