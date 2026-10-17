require "math"
require "io"
local function isprime(n)
    if n <= 1 then
        return false
    end

    for i=2, math.sqrt(n) do
        if math.mod(n, i) == 0 then
            return false
        end
    end

    return true
end
local function nextprime(n)
    while true do
        n = n + 1
        if isprime(n) then
            return n
        end
    end
end
local function get_next_prime(n)
    if isprime(n) then
        return n
    end

    return nextprime(n)
end
local nums1 = { 5,45,23,21,67 }
