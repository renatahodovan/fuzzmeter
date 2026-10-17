local function print_edges(edges, name)
    io.write(name .. ": [")
    for i, edge in ipairs(edges) do
        if i > 1 then io.write(", ") end
        io.write(string.format("(%d, %d, %.2f)", edge.u, edge.v, edge.weight))
    end
    io.write("]\n")
end
local function print_graph(graph, name)
    io.write(name .. ": {\n")
    for i = 1, #graph do
        io.write("  " .. i .. ": {")
        for j = 1, #graph[i] do
            if i ~= j then
                io.write(string.format("%d: %.2f", j, graph[i][j]))
                if j < #graph[i] then io.write(", ") end
            end
        end
        io.write("}" .. (i == #graph and "" or ",") .. "\n")
    end
    io.write("}\n")
end
local function get_length(p1, p2)
    local dx = p1.x - p2.x
    local dy = p1.y - p2.y
    return math.sqrt(dx * dx + dy * dy)
end
local function build_graph(data)
    local n = #data
    local graph = {}

    for i = 1, n do
        graph[i] = {}
        for j = 1, n do
            graph[i][j] = 0.0
        end
    end

    for i = 1, n do
        for j = i + 1, n do
            local dist = get_length(data[i], data[j])
            graph[i][j] = dist
            graph[j][i] = dist -- Symmetric graph
        end
    end

    return graph
end
local function minimum_spanning_tree(graph)
    local n = #graph
    if n == 0 then return {} end

    local edges = {}
    for i = 1, n do
        for j = i + 1, n do
            table.insert(edges, Edge.new(i, j, graph[i][j]))
        end
    end

    -- Sort edges by weight
    table.sort(edges, function(a, b) return a.weight < b.weight end)

    local mst = {}
    local uf = UnionFind.new(n)
    local edges_count = 0

    for _, edge in ipairs(edges) do
        if uf:find(edge.u) ~= uf:find(edge.v) then
            table.insert(mst, edge)
            uf:unite(edge.u, edge.v)
            edges_count = edges_count + 1
            if edges_count == n - 1 then break end -- MST has n-1 edges
        end
    end

    return mst
end
local function find_odd_vertexes(mst, n)
    local degree = {}
    for i = 1, n do degree[i] = 0 end

    for _, edge in ipairs(mst) do
        degree[edge.u] = degree[edge.u] + 1
        degree[edge.v] = degree[edge.v] + 1
    end

    local odd_vertices = {}
    for i = 1, n do
        if degree[i] % 2 ~= 0 then
            table.insert(odd_vertices, i)
        end
    end

    return odd_vertices
end
