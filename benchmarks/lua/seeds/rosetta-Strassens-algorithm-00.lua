local function block_matrix(blocks)
    local m = {}
    local num_hblocks = #blocks
    local num_vblocks = #blocks[1]

    -- Determine dimensions
    local block_height = #blocks[1][1]
    local block_widths = {}
    for j = 1, num_vblocks do
        block_widths[j] = #blocks[1][j][1]
    end

    -- Build the resulting matrix
    for i = 1, block_height * num_hblocks do
        m[i] = {}
    end

    for h = 1, num_hblocks do
        local row_offset = (h - 1) * block_height
        for i = 1, block_height do
            local col_offset = 0
            for v = 1, num_vblocks do
                local block = blocks[h][v]
                for j = 1, block_widths[v] do
                    m[row_offset + i][col_offset + j] = block[i][j]
                end
                col_offset = col_offset + block_widths[v]
            end
        end
    end

    return m
end
local function matrix_multiply(a, b)
    local rows_a, cols_a = #a, #a[1]
    local rows_b, cols_b = #b, #b[1]

    assert(cols_a == rows_b, "Incompatible matrix dimensions for multiplication")

    local result = {}
    for i = 1, rows_a do
        result[i] = {}
        for j = 1, cols_b do
            local sum = 0
            for k = 1, cols_a do
                sum = sum + a[i][k] * b[k][j]
            end
            result[i][j] = sum
        end
    end

    return result
end
local function matrix_add(a, b)
    local rows, cols = #a, #a[1]
    assert(rows == #b and cols == #b[1], "Matrices must have the same dimensions")

    local result = {}
    for i = 1, rows do
        result[i] = {}
        for j = 1, cols do
            result[i][j] = a[i][j] + b[i][j]
        end
    end

    return result
end
local function matrix_subtract(a, b)
    local rows, cols = #a, #a[1]
    assert(rows == #b and cols == #b[1], "Matrices must have the same dimensions")

    local result = {}
    for i = 1, rows do
        result[i] = {}
        for j = 1, cols do
            result[i][j] = a[i][j] - b[i][j]
        end
    end

    return result
end
local function get_submatrix(m, start_row, end_row, start_col, end_col)
    local result = {}
    for i = start_row, end_row do
        local row = {}
        for j = start_col, end_col do
            table.insert(row, m[i][j])
        end
        table.insert(result, row)
    end
    return result
end
