function check(produced, expected)
    assert(type(produced) == type(expected))
    if type(expected) == 'table' then -- i.e. a list
        assert(#produced == #expected)
        for i = 1, #expected do check(produced[i], expected[i]) end
    else
        assert(produced == expected)
    end
end
check(eg_produced, eg_expected)
print("checks out!") -- won't get here if any <i>check()</i> assertion fails
