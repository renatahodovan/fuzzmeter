function test_value(test_number, m, n, edges, expected_result)
    local graph = BipartiteGraph:new(m, n)

    for _, edge in ipairs(edges) do
        graph:add_edge(edge.from, edge.to)
    end

    local result = graph:hopcroft_karp_algorithm()
    print("Test " .. test_number .. ": Result = " .. result .. ", Expected = " .. expected_result)

    if result == expected_result then
        return 1
    end

    print("Test " .. test_number .. " failed.")
    return 0
end
print("Running tests:")
