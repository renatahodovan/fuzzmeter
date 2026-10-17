  Y = 10
  assert(_ENV.Y == 10)
  local x = Y
  Y = x + Y
  assert(_ENV.Y == 20)
  Y = nil
  local code = {}
