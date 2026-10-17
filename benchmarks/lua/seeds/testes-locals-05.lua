local function getenv (f)
  local a,b = debug.getupvalue(f, 1)
  assert(a == '_ENV')
  return b
end
assert(getenv(load"a=3") == _G)
local c = {}; local f = load("a = 3", nil, nil, c)
