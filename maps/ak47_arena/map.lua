-- AK-47 Arena: placeholder script for the first load test.
map.on_tick(function()
  map.state.ticks = (map.state.ticks or 0) + 1
end)
