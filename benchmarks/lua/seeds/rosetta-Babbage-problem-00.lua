k = math.floor(math.sqrt(269696))
if k % 2 == 1 then
    k = k - 1
end
while not ((k * k) % 1000000 == 269696) do
    k = k + 2
end
io.write(string.format("%d * %d = %d\n", k, k, k * k))
