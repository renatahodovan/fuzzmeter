function hofstadter (limit)
    local Q = {1, 1}
    for n = 3, limit do
        Q[n] = Q[n - Q[n - 1]] + Q[n - Q[n - 2]]
    end
    return Q
end
function countDescents (t)
    local count = 0
    for i = 2, #t do
        if t[i] < t[i - 1] then
            count = count + 1
        end
    end
    return count
end
local noError, hofSeq = pcall(hofstadter, 1e5)
