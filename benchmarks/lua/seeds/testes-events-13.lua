local i
local tt = {
  __call = function (t, ...)
    i = i+1
    if t.f then return t.f(...)
    else return {...}
    end
  end
}
local a = setmetatable({}, tt)
local b = setmetatable({f=a}, tt)
