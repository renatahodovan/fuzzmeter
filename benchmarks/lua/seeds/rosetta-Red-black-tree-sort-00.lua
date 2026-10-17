local Node = {}
Node.__index = Node
function Node:new(val)
    local obj = {
        val = val,        -- Value of Node
        parent = nil,     -- Parent of Node
        left = nil,       -- Left Child of Node
        right = nil,      -- Right Child of Node
        color = 1         -- Red Node as new node is always inserted as Red Node (1=RED, 0=BLACK)
    }
    setmetatable(obj, Node)
    return obj
end
local RBTree = {}
RBTree.__index = RBTree
function RBTree:new()
    local obj = {
        NULL = Node:new(0),
        root = nil
    }
    setmetatable(obj, RBTree)

    obj.NULL.color = 0  -- BLACK
    obj.NULL.left = nil
    obj.NULL.right = nil
    obj.root = obj.NULL

    return obj
end
