local function rho(a) return math.exp(-a / 8500) end
local function height(a, z, d)
    local aa = RE + a
    local hh = math.sqrt(aa * aa + d * d - 2 * d * aa * math.cos(math.rad(180 - z)))
    return hh - RE
end
local function column_density(a, z)
    local sum = 0
    local d = 0
    while d < FIN do
        local delta = math.max(DD, DD * d)  -- adaptive step size to avoid it taking forever
        sum = sum + rho(height(a, z, d + 0.5 * delta)) * delta
        d   = d + delta
    end
    return sum
end
