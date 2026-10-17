function removeDigit(digits, le, idx)
    local pows = { 1, 10, 100, 1000, 10000 }

    local sum = 0
    local pow = pows[le - 2 + 1]
    for i = 1, le do
        if i ~= idx then
            sum = sum + digits[i] * pow
            pow = math.floor(pow / 10)
        end
    end
    return sum
end
