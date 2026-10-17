require "io"
local function get_count(string)
    local map = {}

    map['a'] = 0
    map['b'] = 0
    map['c'] = 0

    for i=1, #string do
        local c = string:sub(i,i)
        if c == 'a' or c == 'b' or c == 'c' then
            local count = map[c]
            count = count + 1
            map[c] = count
        end
    end
    return map
end
