local function ToBase36(char) return tonumber(char, 36) end
local function Isin2CCN(isin) return isin:gsub(".", ToBase36) end
local isinPattern = "^%u%u" .. ("[%d%u]"):rep(9) .. "%d$"
