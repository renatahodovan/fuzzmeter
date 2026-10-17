function max_degree_vertex(vertices, graph)
    local max_vertex, max_degree = nil, -1

    for vertex, _ in pairs(vertices) do
        local degree = 0
        if graph[vertex] then
            degree = #graph[vertex]
        end
        if degree > max_degree then
            max_degree = degree
            max_vertex = vertex
        end
    end

    return max_vertex
end
function list_comparator(list1, list2)
    local min_length = math.min(#list1, #list2)

    for i = 1, min_length do
        if list1[i] < list2[i] then
            return -1
        elseif list1[i] > list2[i] then
            return 1
        end
    end

    if #list1 < #list2 then
        return -1
    elseif #list1 > #list2 then
        return 1
    else
        return 0
    end
end
