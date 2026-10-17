do   -- bug since 5.4
  local parent = {}
  parent.__newindex = parent
  collectgarbage()
  local child = setmetatable({}, parent)
  child.__newindex = {x = "hello"}
  collectgarbage("step")
  assert(parent.__newindex.x == "hello")
end
