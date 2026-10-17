do  -- missing continuation bytes
  -- get what is available
  local p, e = utf8.offset("\xE0", 1)
  assert(p == 1 and e == 1)
  local p, e = utf8.offset("\xE0\x9e", -1)
  assert(p == 1 and e == 2)
end
local s = "hello World"
