function f(x)
  return function (y)
    return function (z) return w+x+y+z end
  end
end
y = f(10)
w = 1.345
assert(y(20)(30) == 60+w)
do
  local X, Y
  local a = math.sin(0)

  while a do
    local b = 10
    X = function () return b end   -- closure with upvalue
    if a then break end
  end
  
  do
    local b = 20
    Y = function () return b end   -- closure with upvalue
  end

  -- upvalues must be different
  assert(X() == 10 and Y() == 20)
end
local a = {}
