co = coroutine.wrap(function ()
       coroutine.yield(xpcall(f, g, 10, 20))
     end)
