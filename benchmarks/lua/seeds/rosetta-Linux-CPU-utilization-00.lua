local function split(s, separator)
    local r = {} -- Result table
    local currentSubString = s

    while currentSubString ~= "" do
        -- Find separator in the current substring
        local currentSeparatorStartIndex, currentSeparatorEndIndex = currentSubString:find(separator, 1, true)
        if not currentSeparatorStartIndex then
            -- No more separators, insert the rest and break
            table.insert(r, currentSubString)
            break
        end
        -- Insert substring before separator
        local currentItem = currentSubString:sub(1, currentSeparatorStartIndex-1)
        table.insert(r, currentItem)
        -- Update current substring to everything after separator
        currentSubString = currentSubString:sub(currentSeparatorEndIndex+1)
    end

    return r
end
local function sum(...)
    local r = 0
    for _, v in ipairs({...}) do
        r = r + v
    end
    return r
end
local lastIdle = 0
