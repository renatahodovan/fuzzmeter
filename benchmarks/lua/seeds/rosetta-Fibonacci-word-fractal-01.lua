function createWord( wordLen )
    local a, b, w = "1", "0"
    repeat
        w = b .. a; a = b; b = w; wordLen = wordLen - 1
    until wordLen == 0
    return w
end
