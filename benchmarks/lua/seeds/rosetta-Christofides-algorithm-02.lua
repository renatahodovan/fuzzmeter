local function minimum_weight_matching(mst, graph, odd_vertices)
    local current_odd = {}
    for _, v in ipairs(odd_vertices) do table.insert(current_odd, v) end

    -- Shuffle the current_odd table
    for i = #current_odd, 2, -1 do
        local j = math.random(i)
        current_odd[i], current_odd[j] = current_odd[j], current_odd[i]
    end

    local matched = {}
    for i = 1, #graph do matched[i] = false end

    for i = 1, #current_odd do
        local v = current_odd[i]
        if matched[v] then goto continue end

        local min_length = math.huge
        local closest_u = -1

        for j = i + 1, #current_odd do
            local u = current_odd[j]
            if not matched[u] then
                if graph[v][u] < min_length then
                    min_length = graph[v][u]
                    closest_u = u
                end
            end
        end

        if closest_u ~= -1 then
            table.insert(mst, Edge.new(v, closest_u, min_length))
            matched[v] = true
            matched[closest_u] = true
        end

        ::continue::
    end
end
local function find_eulerian_tour(matched_mst, n)
    if #matched_mst == 0 then return {} end

    local adj = {}
    for i = 1, n do adj[i] = {} end

    local edge_used = {}
    for _, edge in ipairs(matched_mst) do
        table.insert(adj[edge.u], {edge.v, edge})
        table.insert(adj[edge.v], {edge.u, edge})
        edge_used[edge] = false
    end

    local tour = {}
    local current_path = {}

    local start_node = matched_mst[1].u
    table.insert(current_path, start_node)

    while #current_path > 0 do
        local current_node = current_path[#current_path]
        local found_edge = false

        for _, neighbor_info in ipairs(adj[current_node]) do
            local neighbor, edge_ptr = neighbor_info[1], neighbor_info[2]

            if not edge_used[edge_ptr] then
                edge_used[edge_ptr] = true
                table.insert(current_path, neighbor)
                found_edge = true
                break
            end
        end

        if not found_edge then
            table.insert(tour, table.remove(current_path))
        end
    end

    -- Reverse the tour to get the correct order
    local reversed_tour = {}
    for i = #tour, 1, -1 do
        table.insert(reversed_tour, tour[i])
    end

    return reversed_tour
end
local function tsp(data)
    local n = #data

    if n == 0 then return 0.0, {} end
    if n == 1 then return 0.0, {data[1].id} end

    local G = build_graph(data)
    -- print_graph(G, "Graph")

    local MSTree = minimum_spanning_tree(G)
    print_edges(MSTree, "MSTree")

    local odd_vertexes = find_odd_vertexes(MSTree, n)
    print_container(odd_vertexes, "Odd vertexes in MSTree")

    minimum_weight_matching(MSTree, G, odd_vertexes)
    print_edges(MSTree, "Minimum weight matching (MST + Matching Edges)")

    local eulerian_tour = find_eulerian_tour(MSTree, n)
    print_container(eulerian_tour, "Eulerian tour")

    if #eulerian_tour == 0 then
        print("Error: Eulerian tour could not be found.")
        return -1.0, {}
    end

    local path = {}
    local length = 0.0
    local visited = {}
    for i = 1, n do visited[i] = false end

    local current = eulerian_tour[1]
    table.insert(path, current)
    visited[current] = true

    for i = 2, #eulerian_tour do
        local v = eulerian_tour[i]
        if not visited[v] then
            table.insert(path, v)
            visited[v] = true
            length = length + G[current][v]
            current = v
        end
    end

    length = length + G[current][path[1]]
    table.insert(path, path[1])

    print_container(path, "Result path")
    print(string.format("Result length of the path: %.2f", length))

    return length, path
end
