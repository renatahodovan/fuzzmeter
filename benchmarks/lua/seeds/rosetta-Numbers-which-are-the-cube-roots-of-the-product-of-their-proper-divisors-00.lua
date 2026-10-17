function is_1_or_has_eight_divisors (n)
    if n == 1 then return true end
    local divCount, sqr = 2, math.sqrt(n)
    for d = 2, sqr do
        if n % d == 0 then
            divCount = d == sqr and divCount + 1 or divCount + 2
        end
        if divCount > 8 then return false end
    end
    return divCount == 8
end
local count, x = 0, 0
