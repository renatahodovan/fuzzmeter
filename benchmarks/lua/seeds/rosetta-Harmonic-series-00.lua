function harmonic (n)
    if n < 1 or n ~= math.floor(n) then
        error("Argument to harmonic function is not a natural number")
    end
    local Hn = 1
    for i = 2, n do
        Hn = Hn + (1/i)
    end
    return Hn
end
for x = 1, 20 do
    print(x .. " :\t" .. harmonic(x))
end
