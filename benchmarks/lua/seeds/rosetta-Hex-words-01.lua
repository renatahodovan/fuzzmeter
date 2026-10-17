function sumDigits (num)
    local sum, nStr, digit = 0, tostring(num)
    for pos = 1, #nStr do
        digit = tonumber(nStr:sub(pos, pos))
        sum = sum + digit
    end
    return sum
end
function digitalRoot (x)
    while x > 9 do
        x = sumDigits(x)
    end
    return x
end
function buildTable (dct)
    local t, base10 = {}
    for line in dct:gmatch("[^\n]+") do
        if # line > 3 and isHexWord(line) then
            base10 = (tonumber(line, 16))
            table.insert(t, {digitalRoot(base10), line, base10})
        end
    end
    table.sort(t, function (a,b) return a[1] < b[1] end)
    return t
end
function fourDistinct (str)
    local distinct, ch = ""
    for pos = 1, #str do
        ch = str:sub(pos, pos)
        if not string.match(distinct, ch) then
            distinct = distinct .. ch
        end
    end
    return #distinct > 3
end
