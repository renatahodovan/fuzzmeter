local function quineMcCluskey(mintermIndices, numVars)
    -- Convert minterm indices to binary strings
    local mintermsBin = {}

    for _, m in ipairs(mintermIndices) do
        local bin = ""
        for i = numVars - 1, 0, -1 do
            local bit = (m >> i) & 1
            bin = bin .. (bit == 1 and "1" or "0")
        end
        table.insert(mintermsBin, bin)
    end
    table.sort(mintermsBin)

    -- Keep a map from binary string -> numeric minterm for easy lookup later
    local binToNum = {}
    for _, bin in ipairs(mintermsBin) do
        binToNum[bin] = binaryToNumber(bin)
    end

    -- Generate all prime implicants
    local primeImplicants = getPrimeImplicants(mintermsBin)
    -- Create coverage chart and find essential primes
    local chart = createPrimeImplicantChart(primeImplicants, mintermsBin)
    local essentialPIs = getEssentialPrimeImplicants(chart, mintermsBin)

    -- First, build a set of all numeric minterms that each essential covers:
    local coveredByEssential = {}
    for _, pi in ipairs(essentialPIs) do
        local pat = convertToPattern(pi)
        for _, bin in ipairs(mintermsBin) do
            if bin:match(pat) then
                coveredByEssential[binToNum[bin]] = true
            end
        end
    end

    -- Build a list of remaining minterms (numeric) that are not yet covered:
    local remainingMinterms = {}
    for _, m in ipairs(mintermIndices) do
        if not coveredByEssential[m] then
            table.insert(remainingMinterms, m)
        end
    end
    table.sort(remainingMinterms)

    -- If some minterms remain, find a minimal set of non‐essential PIs to cover them
    local finalPIs = {}  -- will contain all chosen PIs (essential + chosen non‐essential)
    for _, pi in ipairs(essentialPIs) do
        table.insert(finalPIs, pi)
    end

    if #remainingMinterms > 0 then
        -- Build a list of non‐essential prime implicants:
        local nonEssentials = {}
        do
            local essSet = {}

            for _, e in ipairs(essentialPIs) do
                essSet[e] = true
            end

            for _, pi in ipairs(primeImplicants) do
                if not essSet[pi] then
                    table.insert(nonEssentials, pi)
                end
            end
        end
        table.sort(nonEssentials)

        -- Build "coverageMap": PI -> list of numeric minterms it covers (intersect with
        -- remaining)
        local coverageMap = {}

        for _, pi in ipairs(nonEssentials) do
            local coveredList = {}
            local pat = convertToPattern(pi)

            for _, bin in ipairs(mintermsBin) do
                local num = binToNum[bin]
                if bin:match(pat) and tableContains(remainingMinterms, num) then
                    table.insert(coveredList, num)
                end
            end

            coverageMap[pi] = coveredList
        end

        -- Find a minimal subset of nonEssentials that covers all "remainingMinterms"
        local chosenNonEssentials = findMinimalCover(nonEssentials, remainingMinterms, coverageMap)
        for _, pi in ipairs(chosenNonEssentials) do
            table.insert(finalPIs, pi)
        end
    end

    local varNames = {}
    for i = 1, numVars do
        varNames[i] = string.char(("A"):byte() + i - 1)
    end

    local expressionTerms = {}
    for _, pi in ipairs(finalPIs) do
        table.insert(expressionTerms, implicantToExpression(pi, varNames))
    end

    if #expressionTerms == 0 then
        return "0"
    end

    return table.concat(expressionTerms, " + ")
end
