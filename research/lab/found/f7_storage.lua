-- What mod.storage can hold: tables, long strings inside tables, bytes, many keys, timing.
return function(lab)
  local st = mod.storage
  lab.note("path=" .. tostring(st.path) .. " schema=" .. tostring(st.schema()))
  local function try(label, key, value)
    local ok, err = st.set(key, value)
    local back = st.get(key)
    local desc
    if type(back) == "table" then
      local n, total, first = 0, 0, nil
      for k, v in pairs(back) do n = n + 1; if type(v) == "string" then total = total + #v end; first = first or (tostring(k) .. ":" .. type(v)) end
      desc = ("table n=%d strbytes=%d first=%s"):format(n, total, tostring(first))
    elseif type(back) == "string" then desc = ("string len=%d"):format(#back)
    else desc = type(back) .. " " .. tostring(back) end
    lab.note(("%-28s set=%s %s | get -> %s"):format(label, tostring(ok), tostring(err or ""), desc))
    return back
  end
  try("number", "t_num", 12.5)
  try("bool", "t_bool", true)
  try("string 200", "t_s200", ("a"):rep(200))
  try("string 255", "t_s255", ("b"):rep(255))
  try("string 256", "t_s256", ("c"):rep(256))
  try("string 1000", "t_s1000", ("d"):rep(1000))
  try("array of 3 numbers", "t_arr", { 1, 2, 3 })
  try("array of 20 x 250", "t_arr20", (function() local t = {} for i = 1, 20 do t[i] = ("e"):rep(250) end return t end)())
  try("array of 20 x 1000", "t_arr20b", (function() local t = {} for i = 1, 20 do t[i] = ("f"):rep(1000) end return t end)())
  try("map of fields", "t_map", { time = 123, medal = 3, name = "x" })
  local nested = try("nested 3 deep", "t_nest", { a = { b = { c = 5, s = "deep" } } })
  if type(nested) == "table" and type(nested.a) == "table" and type(nested.a.b) == "table" then lab.note("nested.a.b.c=" .. tostring(nested.a.b.c)) end
  local bytes = {}
  for i = 1, 255 do bytes[#bytes + 1] = string.char(i) end
  local b = try("bytes 1..255", "t_bytes", table.concat(bytes))
  if type(b) == "string" then
    local bad = 0
    for i = 1, math.min(#b, 255) do if b:byte(i) ~= i then bad = bad + 1 end end
    lab.note(("bytes: len=%d mismatches=%d"):format(#b, bad))
  end
  local t0 = os.clock()
  for i = 1, 200 do st.set("k" .. i, ("g"):rep(250)) end
  lab.note(("200 sets of 250 bytes: %.3f s"):format(os.clock() - t0))
  t0 = os.clock()
  local okm, em = st.migrate(st.schema() + 1, function() for i = 1, 200 do st.set("m" .. i, ("h"):rep(250)) end return true end)
  lab.note(("200 sets inside migrate: %.3f s ok=%s %s"):format(os.clock() - t0, tostring(okm), tostring(em)))
  local n = 0
  for i = 1, 200 do if type(st.get("k" .. i)) == "string" and #st.get("k" .. i) == 250 then n = n + 1 end end
  lab.note("readable keys of 200: " .. n)
  local f = io.open(st.path, "rb"); if f then local d = f:read("*a"); f:close(); lab.note("file bytes=" .. #d .. " head=" .. d:sub(1, 120):gsub("[\r\n]", " ")) end
  for i = 1, 200 do st.delete("k" .. i); st.delete("m" .. i) end
end
