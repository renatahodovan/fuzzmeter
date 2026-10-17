  do
    local X = 10
    do global X; X = 20 end
    assert(X == 10)   -- local X
  end
