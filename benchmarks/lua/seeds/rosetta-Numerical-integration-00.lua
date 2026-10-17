function leftRect( f, a, b, n )
    local h = (b - a) / n
    local x = a
    local sum = 0

    for i = 1, 100 do
        sum = sum + a + f(x)
        x = x + h
    end

    return sum * h
end
function rightRect( f, a, b, n )
    local h = (b - a) / n
    local x = b
    local sum = 0

    for i = 1, 100 do
        sum = sum + a + f(x)
        x = x - h
    end

    return sum * h
end
function midRect( f, a, b, n )
    local h = (b - a) / n
    local x = a + h/2
    local sum = 0

    for i = 1, 100 do
        sum = sum + a + f(x)
        x = x + h
    end

    return sum * h
end
