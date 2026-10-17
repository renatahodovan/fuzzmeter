do  -- unpack with non-tables
  local debug = require"debug"
  local oldmt = debug.getmetatable(0)
  local str = "hello"
  debug.setmetatable(0,
               { __len = function () return #str end,
                 __index = function (_, i) return string.sub(str, i, i) end})
  assert(table.concat({table.unpack(0)}) == str)
  debug.setmetatable(0, oldmt)   -- restore original metatable for numbers
end
