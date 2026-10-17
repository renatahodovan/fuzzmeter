function digits(n)
  if n > 0 then return n % 10, digits(math.floor(n/10)) end
end
function sumsq(a, ...)
  return a and a ^ 2 + sumsq(...) or 0
end
local happy = setmetatable({true, false, false, false}, {
      __index = function(self, n)
         self[n] = self[sumsq(digits(n))]
         return self[n]
      end } )
local function is_happy(n) return happy[n] end
local function isprimeW(n)
    if n < 2 then return false end
    if n % 2 == 0 then return n == 2 end
    if n % 3 == 0 then return n == 3 end
    if n % 5 == 0 then return n == 5 end
    local d = 7
    while d * d <= n do
        if n % d == 0 then return false end
        d = d + 4
        if n % d == 0 then return false end
        d = d + 2
        if n % d == 0 then return false end
        d = d + 4
        if n % d == 0 then return false end
        d = d + 2
        if n % d == 0 then return false end
        d = d + 4
        if n % d == 0 then return false end
        d = d + 6
        if n % d == 0 then return false end
        d = d + 2
        if n % d == 0 then return false end
        d = d + 6
    end
    return true
end
