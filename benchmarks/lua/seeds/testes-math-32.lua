  for i = 1, 100 do
    local x = math.random()
    assert(x == tonumber(tostring(x)))
  end
