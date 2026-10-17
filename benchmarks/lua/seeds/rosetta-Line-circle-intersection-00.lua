EPS = 1e-14
function pts(p)
    local x, y = p.x, p.y
    if x == 0 then
        x = 0
    end
    if y == 0 then
        y = 0
    end
    return "(" .. x .. ", " .. y .. ")"
end
function lts(pl)
    local str = "["
    for i,p in pairs(pl) do
        if i > 1 then
            str = str .. ", "
        end
        str = str .. pts(p)
    end
    return str .. "]"
end
