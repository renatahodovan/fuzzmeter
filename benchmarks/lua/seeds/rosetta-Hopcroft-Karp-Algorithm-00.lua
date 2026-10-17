local BipartiteGraph = {}
BipartiteGraph.__index = BipartiteGraph
function BipartiteGraph:new(m, n)
    local self = {
        m = m,
        n = n,
        adjacency_lists = {},
        pair_u = {},
        pair_v = {},
        levels = {},
        NIL = 0,
        INFINITY = 999999999
    }

    -- Initialize adjacency lists
    for u = 1, m do
        self.adjacency_lists[u] = {}
    end

    -- Initialize pairs
    for u = 1, m do
        self.pair_u[u] = self.NIL
    end
    for v = 1, n do
        self.pair_v[v] = self.NIL
    end

    -- Initialize levels
    for u = 1, m do
        self.levels[u] = self.INFINITY
    end

    setmetatable(self, BipartiteGraph)
    return self
end
function BipartiteGraph:add_edge(u, v)
    if u >= 1 and u <= self.m and v >= 1 and v <= self.n then
        table.insert(self.adjacency_lists[u], v)
    else
        error("Attempt to add an edge (" .. u .. ", " .. v .. ") which is out of bounds")
    end
end
