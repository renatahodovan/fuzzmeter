local Point = {}
Point.__index = Point
function Point.new(x, y, id)
    local self = setmetatable({}, Point)
    self.x = x
    self.y = y
    self.id = id
    return self
end
local Edge = {}
Edge.__index = Edge
function Edge.new(u, v, weight)
    local self = setmetatable({}, Edge)
    self.u = u
    self.v = v
    self.weight = weight
    return self
end
local UnionFind = {}
UnionFind.__index = UnionFind
function UnionFind.new(n)
    local self = setmetatable({}, UnionFind)
    self.parent = {}
    self.rank = {}
    for i = 1, n do
        self.parent[i] = i
        self.rank[i] = 0
    end
    return self
end
function UnionFind:find(i)
    if self.parent[i] ~= i then
        self.parent[i] = self:find(self.parent[i]) -- Path compression
    end
    return self.parent[i]
end
function UnionFind:unite(i, j)
    local root_i = self:find(i)
    local root_j = self:find(j)

    if root_i ~= root_j then
        -- Union by rank
        if self.rank[root_i] < self.rank[root_j] then
            self.parent[root_i] = root_j
        elseif self.rank[root_i] > self.rank[root_j] then
            self.parent[root_j] = root_i
        else
            self.parent[root_j] = root_i
            self.rank[root_i] = self.rank[root_i] + 1
        end
    end
end
local function print_container(container, name)
    io.write(name .. ": [")
    for i, v in ipairs(container) do
        if i > 1 then io.write(", ") end
        io.write(v)
    end
    io.write("]\n")
end
