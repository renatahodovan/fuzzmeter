a = {}
for i=0,50 do a[2^i] = true end
assert(a[#a])
