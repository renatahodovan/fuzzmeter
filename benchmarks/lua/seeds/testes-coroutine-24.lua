co = coroutine.wrap(function ()
  assert(f() == 23); assert(f() == 23); return 10
end)
