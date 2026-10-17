local function comb(n, k)
    if k < 0 or k > n then
        return 0
    end
    k = math.min(k, n-k)
    local res = 1
    for i = 1, k do
        res = res * (n - k + i) / i
    end
    return res
end
