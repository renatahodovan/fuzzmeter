local function binomialTransform(seq, N)
    local res = {}
    local m = #seq

    for n = 1, N do
        local s = 0
        local kmax = (n < m) and n or m
        for k = 1, kmax do
            local a_k = seq[k] or 0
            s = s + binomial(n-1, k-1) * (a_k)
        end
        res[n] = s
    end

    return res
end
local function pascalsTrianglePartialSums(N)
    local tri = {}
    local prev = {1}

    for r = 1, N do
        local sum = 0
        for c = 1, 5 do
            sum = sum + (prev[c] or 0)
        end
        tri[r] = sum

        if r < N then
            local nextRow = {}
            nextRow[1] = 1
            for c = 2, r + 1 do
                nextRow[c] = (prev[c-1] or 0) + (prev[c] or 0)
            end
            prev = nextRow
        end
    end

    return tri
end
