function nonSquare (n)
    return n + math.floor(1/2 + math.sqrt(n))
end
for n = 1, 22 do
    io.write(nonSquare(n) .. " ")
end
print()
