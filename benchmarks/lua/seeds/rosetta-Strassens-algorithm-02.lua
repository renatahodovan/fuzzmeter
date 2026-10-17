local function print_matrix(name, m)
    print(name .. " = {")
    for i = 1, #m do
        io.write("  {")
        for j = 1, #m[1] do
            io.write(m[i][j])
            if j < #m[1] then
                io.write(", ")
            end
        end
        print("}")
    end
    print("}")
end
