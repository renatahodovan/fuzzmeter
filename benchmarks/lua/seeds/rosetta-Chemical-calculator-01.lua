function replaceParens(s)
    local letter = "s"
    while true do
        local start = string.find(s, "(", 1, true)
        if start == nil then
            break
        end

        for i=start,s:len() do
            local c = s:sub(i,i)
            if c == ')' then
                local expr = s:sub(start + 1, i - 1)
                local symbol = '@' .. letter
                local search = s:sub(start, i)
                s = replaceFirst(s, search, symbol)
                atomicMass[symbol] = evaluate(expr)
                letter = string.char(string.byte(letter) + 1)
                break
            end
            if c == '(' then
                start = i
            end
        end
    end
    return s
end
