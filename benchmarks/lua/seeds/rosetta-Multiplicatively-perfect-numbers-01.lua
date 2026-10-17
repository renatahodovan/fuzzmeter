local function is_mpn(n)
    local first, second = 0, 0
    local delta = 1 + (n % 2)
    local d = delta + 1

    while d * d <= n do
        if n % d == 0 then
            if second ~= 0 then
                return false
            end

            first = d
            local q = math.floor(n / d)

            if q ~= d then
                second = q
            end
        end
        d = d + delta
    end

    return first * second == n
end
