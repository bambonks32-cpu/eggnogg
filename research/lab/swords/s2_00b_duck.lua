return function(lab)
  local C = lab.include("s2_common"); C.setup(lab)
  for _, gap in ipairs({40, 60, 80}) do
    for _, dt in ipairs({1, 3, 8}) do
      local seq = {}
      C.duel2(gap, { pre1 = function(t) seq[#seq+1] = C.sh(1); if t == dt then return "down+jump" end; return t >= dt and "down" or "" end })
      lab.run(20, nil, "down", { log=false, each=function() seq[#seq+1] = C.sh(1) end })
      lab.note(("gap %d duck at settle t%d: %s"):format(gap, dt, table.concat(seq)))
    end
  end
end
