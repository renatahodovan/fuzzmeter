local function getEssentialPrimeImplicants(chart, minterms)
    local essentialsLookup = {}
    local primeImplicants = {}

    for pi, _ in pairs(chart) do
        table.insert(primeImplicants, pi)
    end
    table.sort(primeImplicants)

    local numMinterms = #minterms

    -- Check each minterm (column) for single coverage
    for col = 1, numMinterms do
        local covering = {}

        for _, pi in ipairs(primeImplicants) do
            local covStr = chart[pi]
            if covStr:sub(col, col) == "1" then
                table.insert(covering, pi)
            end
        end
        if #covering == 1 then
            essentialsLookup[covering[1]] = true
        end
    end

    local essentials = {}
    for pi, _ in pairs(essentialsLookup) do
        table.insert(essentials, pi)
    end
    table.sort(essentials)

    return essentials
end
local function implicantToExpression(implicant, varNames)
    local terms = {}

    for i = 1, #implicant do
        local bit = implicant:sub(i, i)
        local var = varNames[i]
        if bit == "1" then
            table.insert(terms, var)
        elseif bit == "0" then
            table.insert(terms, var.."'")
        end
    end
    if #terms == 0 then
        return "1"
    end

    return table.concat(terms, "")
end
