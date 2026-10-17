local function bernoullisTriangle(n, k)
    return moses.sum(moses.map(moses.range(k+1), function (v)
        return comb(n, v-1)
    end))
end
