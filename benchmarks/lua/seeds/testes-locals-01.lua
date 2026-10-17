local function f(x) x = nil; return x end
assert(f(10) == nil)
