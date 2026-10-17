function getFromWeb (url)
    local body, statusCode, headers, statusText = http.request(url)
    if statusCode == 200 then
        return body
    else
        error(statusText)
    end
end
function isHexWord (word)
    local hexLetters, ch = "abcdef"
    for pos = 1, #word do
        ch = word:sub(pos, pos)
        if not string.find(hexLetters, ch) then return false end
    end
    return true
end
