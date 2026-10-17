local Edge = {}
Edge.__index = Edge
function Edge:new(from, to)
    local obj = {
        from = from,
        to = to
    }
    setmetatable(obj, Edge)
    return obj
end
function Edge:getFrom()
    return self.from
end
function Edge:getTo()
    return self.to
end
local Digraph = {}
Digraph.__index = Digraph
function Digraph:new(vertexCount)
    if vertexCount < 0 then
        error("Number of vertices must be non-negative")
    end

    local obj = {
        vertexCount = vertexCount,
        edgeCount = 0,
        adjacencyLists = {}
    }

    -- Initialize adjacency lists (Lua arrays are 1-indexed, but we'll use 0-based indexing)
    for i = 0, vertexCount - 1 do
        obj.adjacencyLists[i] = {}
    end

    setmetatable(obj, Digraph)
    return obj
end
function Digraph:addEdge(from, to)
    self:validateVertex(from)
    self:validateVertex(to)
    table.insert(self.adjacencyLists[from], to)
    self.edgeCount = self.edgeCount + 1
end
function Digraph:toString()
    local result = "Digraph has " .. self.vertexCount .. " vertices and " .. self.edgeCount .. " edges\nAdjacency lists:\n"

    for vertex = 0, self.vertexCount - 1 do
        local prefix = vertex < 10 and (" " .. vertex .. ": ") or (vertex .. ": ")

        -- Sort the adjacency list
        local sorted = {}
        for _, v in ipairs(self.adjacencyLists[vertex]) do
            table.insert(sorted, v)
        end
        table.sort(sorted)

        result = result .. prefix .. table.concat(sorted, " ") .. "\n"
    end
    return result
end
function Digraph:getVertexCount()
    return self.vertexCount
end
function Digraph:getEdgeCount()
    return self.edgeCount
end
function Digraph:getAdjacencyList(vertex)
    self:validateVertex(vertex)
    return self.adjacencyLists[vertex]
end
function Digraph:validateVertex(vertex)
    if vertex < 0 or vertex >= self.vertexCount then
        error("Vertex must be between 0 and " .. (self.vertexCount - 1) .. ": " .. vertex)
    end
end
local Stack = {}
Stack.__index = Stack
function Stack:new()
    local obj = {
        items = {}
    }
    setmetatable(obj, Stack)
    return obj
end
