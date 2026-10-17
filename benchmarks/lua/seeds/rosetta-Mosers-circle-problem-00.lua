local function binomial(n, k)
    if k < 0 or k > n then
        return 0
    end

    k = (k > n - k) and (n - k) or k
    if k == 0 then
        return 1
    end

    local num = 1
    local den = 1

    for i = 1, k do
        num = num * (n - (k - i))
        den = den * i
    end

    return num / den
end
local function moser(n)
    return 1 + binomial(n, 2) + binomial(n, 4)
end
