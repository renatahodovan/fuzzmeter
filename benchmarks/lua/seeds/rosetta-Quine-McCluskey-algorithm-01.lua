local function checkMintermDifference(m1, m2)
    local i1 = binaryToNumber(m1:gsub("-", "0"))
    local i2 = binaryToNumber(m2:gsub("-", "0"))
    local x = i1 ~ i2
    return x ~= 0 and (x & (x - 1)) == 0
end
local function getPrimeImplicants(minterms)
    -- "minterms" is a sorted list of strings (e.g., { "0001", "0011", "0111", ... }
    -- or containing "-").
    local length = #minterms
    local mergedFlags = {}
    for i = 1, length do
        mergedFlags[i] = false
    end
    local mergesCount = 0

    local newImplicants = {}
    local newLookup = {}

    -- Try to merge all possible pairs of implicants
    for i = 1, length do
        for j = i + 1, length do
            local m1 = minterms[i]
            local m2 = minterms[j]

            if areDashesAligned(m1, m2) and checkMintermDifference(m1, m2) then
                local merged = mergeMinterms(m1, m2)
                if not newLookup[merged] then
                    table.insert(newImplicants, merged)
                    newLookup[merged] = true
                end
                mergesCount = mergesCount + 1
                mergedFlags[i] = true
                mergedFlags[j] = true
            end
        end
    end

    -- Collect implicants that couldn't be merged in this round
    local primeThisRound = {}
    for idx = 1, length do
        if not mergedFlags[idx] then
            local m = minterms[idx]
            if not newLookup[m] then
                table.insert(primeThisRound, m)
                newLookup[m] = true
            end
        end
    end

    -- Base case: no more merges possible
    if mergesCount == 0 then
        table.sort(primeThisRound)
        return primeThisRound
    end

    -- Combine new implicants with primes from this round and recurse
    local combined = {}
    for _, v in ipairs(newImplicants) do
        if not tableContains(combined, v) then
            table.insert(combined, v)
        end
    end
    for _, v in ipairs(primeThisRound) do
        if not tableContains(combined, v) then
            table.insert(combined, v)
        end
    end
    table.sort(combined)

    return getPrimeImplicants(combined)
end
local function convertToPattern(implicant)
    local pattern = {"^"}

    for i = 1, #implicant do
        local c = implicant:sub(i, i)
        if c == "-" then
            table.insert(pattern, "[01]")
        else
            table.insert(pattern, c)
        end
    end

    table.insert(pattern, "$")
    return table.concat(pattern)
end
local function createPrimeImplicantChart(primeImplicants, minterms)
    local chart = {}
    for _, pi in ipairs(primeImplicants) do
        chart[pi] = ""
    end

    local patterns = {}
    for _, pi in ipairs(primeImplicants) do
        patterns[pi] = convertToPattern(pi)
    end

    for _, pi in ipairs(primeImplicants) do
        local pat = patterns[pi]
        local coverage = {}

        for _, m in ipairs(minterms) do
            if m:match(pat) then
                table.insert(coverage, "1")
            else
                table.insert(coverage, "0")
            end
        end

        chart[pi] = table.concat(coverage)
    end

    return chart
end
