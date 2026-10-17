eg_expected = { -- expected Lua data structure of the reader (lpeg.match)
    {'data', '"quoted data"', 123, 4.5},
    {'data', {'!@#', {4.5}, '"(more"', '"data)"'}}
}
