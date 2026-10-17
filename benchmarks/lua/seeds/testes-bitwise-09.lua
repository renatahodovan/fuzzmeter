assert(not pcall(function () return "0xffffffffffffffff.0" | 0 end))
assert(not pcall(function () return "0xffffffffffffffff\0" | 0 end))
print'+'
