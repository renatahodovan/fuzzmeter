local function serialize(t, depth)
    depth = depth or 0
    if type(t) ~= "table" then
        if type(t) == "string" then
            return '"' .. t .. '"'
        else
            return tostring(t)
        end
    end

    local result = "{"
    local first = true
    for i, v in ipairs(t) do
        if not first then
            result = result .. ", "
        end
        result = result .. serialize(v, depth + 1)
        first = false
    end
    result = result .. "}"
    return result
end
