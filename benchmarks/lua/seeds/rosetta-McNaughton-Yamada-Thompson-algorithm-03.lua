local function main()
    local infixes = {"a.b.c*", "a.(b|d).c*", "(a.(b|d))*", "a.(b.b)*.c"}
    local strings = {"", "abc", "abbc", "abcc", "abad", "abbbc"}

    for _, infix in ipairs(infixes) do
        for _, string in ipairs(strings) do
            local result = match_regex(string, infix)
            print((result and "True " or "False ") .. infix .. " " .. string)
        end
        print()
    end
end
