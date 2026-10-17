function solve(triangle)

    -- Get total number of rows in triangle.
    local nRows = table.getn(triangle)

    -- Start at 2nd-to-last row and work up to the top.
    for row = nRows-1, 1, -1 do

        -- For each value in row, add the max of the 2 children beneath it.
        for i = 1, row do
            local child1 = triangle[row+1][i]
            local child2 = triangle[row+1][i+1]
            triangle[row][i] = triangle[row][i] + math.max(child1, child2)
        end

    end

    -- The top of the triangle now holds the answer.
    return triangle[1][1];

end
