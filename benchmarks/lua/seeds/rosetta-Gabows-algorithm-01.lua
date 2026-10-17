local function main()
    -- Create edges
    local edges = {
        Edge:new(4, 2), Edge:new(2, 3), Edge:new(3, 2), Edge:new(6, 0), Edge:new(0, 1),
        Edge:new(2, 0), Edge:new(11, 12), Edge:new(12, 9), Edge:new(9, 10), Edge:new(9, 11),
        Edge:new(8, 9), Edge:new(10, 12), Edge:new(0, 5), Edge:new(5, 4), Edge:new(3, 5),
        Edge:new(6, 4), Edge:new(6, 9), Edge:new(7, 6), Edge:new(7, 8), Edge:new(8, 7),
        Edge:new(5, 3), Edge:new(0, 6)
    }

    -- Create digraph
    local digraph = Digraph:new(13)

    -- Add edges
    for _, edge in ipairs(edges) do
        digraph:addEdge(edge:getFrom(), edge:getTo())
    end

    print("Constructed digraph:")
    print(digraph:toString())

    -- Run Gabow's algorithm
    local gabowSCC = GabowSCC:new(digraph)
    print("It has " .. gabowSCC:getStronglyConnectedComponentCount() .. " strongly connected components.")

    -- Get components
    local components = gabowSCC:getComponents()
    print("\nComponents:")
    for i = 0, gabowSCC:getStronglyConnectedComponentCount() - 1 do
        local component = components[i]
        print("Component " .. i .. ": " .. table.concat(component, " "))
    end

    -- Example connectivity checks
    print("\nExample connectivity checks:")
    print("Vertices 0 and 3 strongly connected? " ..
          (gabowSCC:isStronglyConnected(0, 3) and "true" or "false"))
    print("Vertices 0 and 7 strongly connected? " ..
          (gabowSCC:isStronglyConnected(0, 7) and "true" or "false"))
    print("Vertices 9 and 12 strongly connected? " ..
          (gabowSCC:isStronglyConnected(9, 12) and "true" or "false"))
    print("Component ID of vertex 5: " .. gabowSCC:getComponentID(5))
    print("Component ID of vertex 8: " .. gabowSCC:getComponentID(8))
end
