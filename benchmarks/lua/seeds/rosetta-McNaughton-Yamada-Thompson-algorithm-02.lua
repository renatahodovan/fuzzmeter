local function compile_regex(postfix)
    local nfa_stack = {}

    for i = 1, #postfix do
        local ch = postfix:sub(i, i)

        if ch == '*' then
            local nfa1 = table.remove(nfa_stack)
            local initial = State:new()
            local accept = State:new()
            initial.edge1 = nfa1.initial
            initial.edge2 = accept
            nfa1.accept.edge1 = nfa1.initial
            nfa1.accept.edge2 = accept
            table.insert(nfa_stack, NFA:new(initial, accept))
        elseif ch == '.' then
            local nfa2 = table.remove(nfa_stack)
            local nfa1 = table.remove(nfa_stack)
            nfa1.accept.edge1 = nfa2.initial
            table.insert(nfa_stack, NFA:new(nfa1.initial, nfa2.accept))
        elseif ch == '|' then
            local nfa2 = table.remove(nfa_stack)
            local nfa1 = table.remove(nfa_stack)
            local initial = State:new()
            local accept = State:new()
            initial.edge1 = nfa1.initial
            initial.edge2 = nfa2.initial
            nfa1.accept.edge1 = accept
            nfa2.accept.edge1 = accept
            table.insert(nfa_stack, NFA:new(initial, accept))
        elseif ch == '+' then
            local nfa1 = table.remove(nfa_stack)
            local initial = State:new()
            local accept = State:new()
            initial.edge1 = nfa1.initial
            nfa1.accept.edge1 = nfa1.initial
            nfa1.accept.edge2 = accept
            table.insert(nfa_stack, NFA:new(initial, accept))
        elseif ch == '?' then
            local nfa1 = table.remove(nfa_stack)
            local initial = State:new()
            local accept = State:new()
            initial.edge1 = nfa1.initial
            initial.edge2 = accept
            nfa1.accept.edge1 = accept
            table.insert(nfa_stack, NFA:new(initial, accept))
        else  -- Literal character
            local initial = State:new(ch)
            local accept = State:new()
            initial.edge1 = accept
            table.insert(nfa_stack, NFA:new(initial, accept))
        end
    end

    return nfa_stack[#nfa_stack]
end
local function match_regex(text, infix)
    local postfix = shunt(infix)
    -- Uncomment the next line to see the postfix expression
    -- print("Postfix: " .. postfix)

    local nfa = compile_regex(postfix)

    local current = followes(nfa.initial)
    local next_states = {}

    for i = 1, #text do
        local ch = text:sub(i, i)
        for _, state in ipairs(current) do
            if state.label == ch then
                local follow = followes(state.edge1)
                for _, s in ipairs(follow) do
                    table.insert(next_states, s)
                end
            end
        end
        current = next_states
        next_states = {}
    end

    return contains_state(current, nfa.accept)
end
