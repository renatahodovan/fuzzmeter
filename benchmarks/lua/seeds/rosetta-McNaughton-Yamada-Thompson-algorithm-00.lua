local State = {}
State.__index = State
function State:new(label)
    local obj = {
        label = label or "\0",
        edge1 = nil,
        edge2 = nil
    }
    setmetatable(obj, self)
    return obj
end
local NFA = {}
NFA.__index = NFA
function NFA:new(initial, accept)
    local obj = {
        initial = initial,
        accept = accept
    }
    setmetatable(obj, self)
    return obj
end
