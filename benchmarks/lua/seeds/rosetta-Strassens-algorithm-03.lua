local function run_examples()
    local a = {
        {1, 2},
        {3, 4}
    }

    local b = {
        {5, 6},
        {7, 8}
    }

    local c = {
        {1, 1, 1, 1},
        {2, 4, 8, 16},
        {3, 9, 27, 81},
        {4, 16, 64, 256}
    }

    local d = {
        {4, -3, 4/3, -1/4},
        {-13/3, 19/4, -7/3, 11/24},
        {3/2, -2, 7/6, -1/4},
        {-1/6, 1/4, -1/6, 1/24}
    }

    local e = {
        {1, 2, 3, 4},
        {5, 6, 7, 8},
        {9, 10, 11, 12},
        {13, 14, 15, 16}
    }

    local f = {
        {1, 0, 0, 0},
        {0, 1, 0, 0},
        {0, 0, 1, 0},
        {0, 0, 0, 1}
    }

    print("Naive matrix multiplication:")
    print_matrix("  a * b", matrix_multiply(a, b))
    print_matrix("  c * d", matrix_round(matrix_multiply(c, d), 0))
    print_matrix("  e * f", matrix_multiply(e, f))

    print("\nStrassen's matrix multiplication:")
    print_matrix("  a * b", strassen_multiply(a, b))
    print_matrix("  c * d", matrix_round(strassen_multiply(c, d), 0))
    print_matrix("  e * f", strassen_multiply(e, f))
end
