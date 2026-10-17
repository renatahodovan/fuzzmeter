function showTable (t)
    print("\n\nRoot\tWord\tBase 10")
    print("====\t====\t=======")
    for i, v in ipairs(t) do
        print(unpack(v))
    end
    print("\nTable length: " .. #t)
end
