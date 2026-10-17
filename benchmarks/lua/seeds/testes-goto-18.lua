  a = nil; b = nil; c = nil; d = nil
  local a, b = 100, 200
  do
    global a, b = a, b
  end
  assert(_ENV.a == 100 and _ENV.b == 200)
  _ENV.a = nil; _ENV.b = nil
  assert(_ENV.a == nil and _ENV.b == nil and _ENV.c == nil and _ENV.d == nil)
  local code = {}
