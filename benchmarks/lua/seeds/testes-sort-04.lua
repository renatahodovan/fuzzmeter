local a = setmetatable({}, {__len = function () return -1 end})
assert(#a == -1)
