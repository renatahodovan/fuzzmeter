  local f = assert(load("global print = 10"))
  local st, msg = pcall(f)
  assert(string.find(msg, "global 'print' already defined"))
  local f = assert(load("local _ENV = {AA = false}; global AA = 10"))
  local st, msg = pcall(f)
  assert(string.find(msg, "global 'AA' already defined"))
print'OK'
