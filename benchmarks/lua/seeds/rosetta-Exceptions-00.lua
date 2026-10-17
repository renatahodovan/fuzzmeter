function throw_error_with_arg(arg)
    return "hello!"
end
local status, result = pcall(throw_error_with_arg, "foobar 123")
      print("function returned ", result, ", but had errors.")
    print("result = ", result)
