local a, b, c = xpcall(string.find, error, "alo", "al")
assert(a and b == 1 and c == 2)
