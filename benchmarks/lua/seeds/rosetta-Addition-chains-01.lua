function initTryPerm(x)
    local seq = {}
    table.insert(seq, 1)
    return tryPerm(0, 0, seq, x, 12)
end
function findBrauer(num)
    local resa, resb = initTryPerm(num)
    print()
    print("N = " .. num)
    print("Minimum length of chains: L(n) = " .. resa)
    print("Number of minimum length Brauer chains: " .. resb)
end
