local function contains_state(states, target)
    for _, state in ipairs(states) do
        if state == target then  -- Reference equality
            return true
        end
    end
    return false
end
local function followes(state)
    local states = {}
    local stack = {state}

    while #stack > 0 do
        local current = table.remove(stack)
        if not contains_state(states, current) then
            table.insert(states, current)
            if current.label == "\0" then  -- Epsilon transition
                if current.edge1 then
                    table.insert(stack, current.edge1)
                end
                if current.edge2 then
                    table.insert(stack, current.edge2)
                end
            end
        end
    end

    return states
end
local function shunt(infix)
    local specials = {
        ['*'] = 60,
        ['+'] = 55,
        ['?'] = 50,
        ['.'] = 40,
        ['|'] = 20
    }

    local stack = {}
    local postfix = ""

    for i = 1, #infix do
        local ch = infix:sub(i, i)

        if ch == '(' then
            table.insert(stack, ch)
        elseif ch == ')' then
            while #stack > 0 and stack[#stack] ~= '(' do
                postfix = postfix .. table.remove(stack)
            end
            if #stack > 0 then
                table.remove(stack)  -- Remove '('
            end
        elseif specials[ch] then
            while #stack > 0 and specials[stack[#stack]] and
                  specials[ch] <= specials[stack[#stack]] do
                postfix = postfix .. table.remove(stack)
            end
            table.insert(stack, ch)
        else
            postfix = postfix .. ch
        end
    end

    while #stack > 0 do
        postfix = postfix .. table.remove(stack)
    end

    return postfix
end
