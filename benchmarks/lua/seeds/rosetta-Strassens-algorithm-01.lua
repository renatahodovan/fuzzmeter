local function strassen_multiply(a, b)
    local n = #a
    local m = #a[1]

    assert(n == m, "Matrix must be square")
    assert(n == #b and n == #b[1], "Matrices must have the same dimensions")

    -- Check if size is a power of 2
    local temp = n
    while temp > 1 do
        assert(temp % 2 == 0, "Matrix dimension must be a power of 2")
        temp = temp / 2
    end

    if n == 1 then
        return {{a[1][1] * b[1][1]}}
    end

    local half = n // 2

    -- Partition matrices into quadrants
    local a11 = get_submatrix(a, 1, half, 1, half)
    local a12 = get_submatrix(a, 1, half, half+1, n)
    local a21 = get_submatrix(a, half+1, n, 1, half)
    local a22 = get_submatrix(a, half+1, n, half+1, n)

    local b11 = get_submatrix(b, 1, half, 1, half)
    local b12 = get_submatrix(b, 1, half, half+1, n)
    local b21 = get_submatrix(b, half+1, n, 1, half)
    local b22 = get_submatrix(b, half+1, n, half+1, n)

    -- Calculate the seven products
    local m1 = strassen_multiply(matrix_add(a11, a22), matrix_add(b11, b22))
    local m2 = strassen_multiply(matrix_add(a21, a22), b11)
    local m3 = strassen_multiply(a11, matrix_subtract(b12, b22))
    local m4 = strassen_multiply(a22, matrix_subtract(b21, b11))
    local m5 = strassen_multiply(matrix_add(a11, a12), b22)
    local m6 = strassen_multiply(matrix_subtract(a21, a11), matrix_add(b11, b12))
    local m7 = strassen_multiply(matrix_subtract(a12, a22), matrix_add(b21, b22))

    -- Calculate the four quadrants of the result
    local c11 = matrix_add(matrix_subtract(matrix_add(m1, m4), m5), m7)
    local c12 = matrix_add(m3, m5)
    local c21 = matrix_add(m2, m4)
    local c22 = matrix_add(matrix_subtract(matrix_add(m1, m3), m2), m6)

    -- Combine quadrants into a single matrix
    return block_matrix({{c11, c12}, {c21, c22}})
end
local function matrix_round(m, digits)
    local result = {}
    local mult = 10^digits

    for i = 1, #m do
        result[i] = {}
        for j = 1, #m[1] do
            if digits then
                result[i][j] = math.floor(m[i][j] * mult + 0.5) / mult
            else
                result[i][j] = math.floor(m[i][j] + 0.5)
            end
        end
    end

    return result
end
