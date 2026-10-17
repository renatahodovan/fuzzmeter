local function formatBinary(data)
    return (data:gsub(".", charToHex)
                :gsub(".", hexToBin)
                :gsub("........", "%0 "))
end
