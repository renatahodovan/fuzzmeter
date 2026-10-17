do   print("testing local constants")
  global assert<const>, load, string, X
  X = 1   -- not a constant
  local a<const>, b, c<const> = 10, 20, 30
  b = a + c + b    -- 'b' is not constant
  assert(a == 10 and b == 60 and c == 30)

  local function checkro (name, code)
    local st, msg = load(code)
    local gab = string.format("attempt to assign to const variable '%s'", name)
    assert(not st and string.find(msg, gab))
  end

  checkro("y", "local x, y <const>, z = 10, 20, 30; x = 11; y = 12")
  checkro("x", "local x <const>, y, z <const> = 10, 20, 30; x = 11")
  checkro("z", "local x <const>, y, z <const> = 10, 20, 30; y = 10; z = 11")
  checkro("foo", "local<const> foo = 10; function foo() end")
  checkro("foo", "local<const> foo <const> = {}; function foo() end")
  checkro("foo", "global<const> foo <const>; function foo() end")
  checkro("XX", "global XX <const>; XX = 10")
  checkro("XX", "local _ENV; global XX <const>; XX = 10")

  checkro("z", [[
    local a, z <const>, b = 10;
    function foo() a = 20; z = 32; end
  ]])

  checkro("var1", [[
    local a, var1 <const> = 10;
    function foo() a = 20; z = function () var1 = 12; end  end
  ]])

  checkro("var1", [[
    global a, var1 <const>, z;
    local function foo() a = 20; z = function () var1 = 12; end  end
  ]])
end
print"testing to-be-closed variables"
do
  local st, msg = load("local <close> a, b")
  assert(not st and string.find(msg, "multiple"))

  local st, msg = load("local a<close>, b<close>")
  assert(not st and string.find(msg, "multiple"))
end
local function stack(n) n = ((n == 0) or stack(n - 1)) end
local function func2close (f, x, y)
  local obj = setmetatable({}, {__close = f})
  if x then
    return x, obj, y
  else
    return obj
  end
end
