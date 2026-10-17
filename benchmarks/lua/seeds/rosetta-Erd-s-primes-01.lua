function isErdos (p)
    local k, factK = 1
    repeat
        factK = factorial(k)
        if isPrime(p - factK) then return false end
        k = k + 1
    until factK >= p
    return true
end
