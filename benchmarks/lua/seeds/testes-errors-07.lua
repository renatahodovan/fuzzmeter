local function stxlineerror (s, l, w)
  local err,msg = load(s)
  local line = tonumber(string.match(msg, ":(%d+):"))
  assert((line == l or (not line and not l)) and string.find(msg, w, 1, true))
end
stxlineerror([[
::L1::
::L1::
]], 2, "already defined")
