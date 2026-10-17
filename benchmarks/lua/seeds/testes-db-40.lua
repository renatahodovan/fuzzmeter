local function g(x)
    coroutine.yield(x)
end
local function f (i)
  debug.sethook(function () end, "l")
  for j=1,1000 do
    g(i+j)
  end
end
local co = coroutine.wrap(f)
co(10)
pcall(co)
