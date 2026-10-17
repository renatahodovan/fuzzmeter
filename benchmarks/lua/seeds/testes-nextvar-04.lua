x = false
local i = 0
for k,v in ipairs{true,false,true,false} do
  i = i + 1
  x = not x
  assert(x == v)
end
assert(i == 4)
assert(type(ipairs{}) == 'function' and ipairs{} == ipairs{})
