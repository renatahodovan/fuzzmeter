local function checkerr (code, err)
  local st, msg = load(code)
  assert(not st and string.find(msg, err))
end
  checkerr("global none; X = 1", "variable 'X'")
