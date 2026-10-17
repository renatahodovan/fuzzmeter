function indexOf(haystack, needle)
    for idx,straw in pairs(haystack) do
        if straw == needle then
            return idx
        end
    end

    return -1
end
function getDigits(n, le, digits)
    while n > 0 do
        local r = n % 10
        if r == 0 or indexOf(digits, r) > 0 then
            return false
        end
        le = le - 1
        digits[le + 1] = r
        n = math.floor(n / 10)
    end
    return true
end
