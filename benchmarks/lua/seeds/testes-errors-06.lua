local p = [[
  function g() f() end
  function f(x) error('a', XX) end
g()
]]
