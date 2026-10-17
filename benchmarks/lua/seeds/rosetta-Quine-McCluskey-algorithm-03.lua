local function findMinimalCover(nonEssentials, remainingMinterms, coverageMap)
    -- Convert remainingMinterms to a lookup for fast check:
    local toCover = {}
    for _, m in ipairs(remainingMinterms) do
        toCover[m] = true
    end

    local bestSolution = nil
    local bestCount = math.huge

    -- Utility: check if a candidate set of PIs covers all needed minterms:
    local function coversAll(candidateSet)
        local coveredLookup = {}

        for _, pi in ipairs(candidateSet) do
            for _, m in ipairs(coverageMap[pi]) do
                coveredLookup[m] = true
            end
        end

        -- Make sure every minterm in "remainingMinterms" is covered:
        for _, m in ipairs(remainingMinterms) do
            if not coveredLookup[m] then
                return false
            end
        end

        return true
    end

    -- Generate combinations of size k recursively:
    local function combine(startIdx, k, current)
        if #current == k then
            if coversAll(current) then
                -- Found a valid cover of size k, record and stop early
                bestSolution = {table.unpack(current)}
                bestCount = k
                return true
            end
            return false
        end
        for i = startIdx, #nonEssentials do
            if (#current + 1) <= k then
                table.insert(current, nonEssentials[i])
                local found = combine(i+1, k, current)
                table.remove(current)  -- backtrack
                if found then
                    return true
                end
            end
        end
        return false
    end

    -- Try combination sizes from 1 upward:
    for k = 1, #nonEssentials do
        if combine(1, k, {}) then
            break
        end
    end

    if bestSolution then
        table.sort(bestSolution)
    else
        bestSolution = {}
    end

    return bestSolution
end
