    global function foo (x)
      if x == 0 then return 1 else return 2 * foo(x - 1) end
    end
