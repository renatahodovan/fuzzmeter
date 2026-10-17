local table1 = {1,2,3}
local refTab = {}
for i = 1, 10 do refTab[i] = table1 end
function copy (t)
    local new = {}
    for k, v in pairs(t) do new[k] = v end
    return new
end
local copyTab = {}
for i = 1, 10 do copyTab[i] = copy(table1) end
