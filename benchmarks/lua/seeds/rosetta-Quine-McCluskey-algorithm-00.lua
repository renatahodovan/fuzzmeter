local function binaryToNumber(binStr)
    local result = 0
    for i = 1, #binStr do
        local c = binStr:sub(i, i)
        if c ~= "0" and c ~= "1" then
            error("Invalid binary digit: "..c)
        end
        result = result * 2 + (c == "1" and 1 or 0)
    end
    return result
end
local function tableContains(t, val)
    for _, v in ipairs(t) do
        if val == v then
            return true
        end
    end
    return false
end
local function mergeMinterms(m1, m2)
    local length = #m1
    local merged = {}

    for i = 1, length do
        local b1 = m1:sub(i, i)
        local b2 = m2:sub(i, i)

        if b1 ~= b2 then
            table.insert(merged, "-")
        else
            table.insert(merged, b1)
        end
    end

    return table.concat(merged)
end
local function areDashesAligned(m1, m2)
    local length = #m1
    for i = 1, length do
        local b1 = m1:sub(i, i)
        local b2 = m2:sub(i, i)

        if (b1 == "-" and b2 ~= "-") or (b2 == "-" and b1 ~= "-") then
            return false
        end
    end
    return true
end
