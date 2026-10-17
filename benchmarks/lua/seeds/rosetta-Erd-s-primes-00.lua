function isPrime (x)
    if x < 2 then return false end
    if x < 4 then return true end
    if x % 2 == 0 then return false end
    for d = 3, math.sqrt(x), 2 do
        if x % d == 0 then return false end
    end
    return true
end
function primes ()
    local x, maxInt = 3, 2^53
    local function yieldPrimes ()
        coroutine.yield(2)
        repeat
            if isPrime(x) then coroutine.yield(x) end
            x = x + 2
        until x == maxInt
    end
    return coroutine.wrap(function() yieldPrimes() end)
end
function factorial (n)
    local f = 1
    for i = 2, n do
        f = f * i
    end
    return f
end
