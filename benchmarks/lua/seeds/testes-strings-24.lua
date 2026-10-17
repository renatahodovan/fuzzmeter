assert(string.format("%.0s", "alo")  == "")
assert(string.format("%.s", "alo")  == "")
assert(string.match(string.format("% 1.0E", 100), "^ 1E%+0+2$"))
assert(string.match(string.format("% .1g", 2^10), "^ 1e%+0+3$"))
local function check (fmt, msg)
  checkerror(msg, string.format, fmt, 10)
end
local aux = string.rep('0', 600)
