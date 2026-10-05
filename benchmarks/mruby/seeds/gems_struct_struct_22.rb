def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
assert("Struct#initialize_copy requires struct to be the same type") do
  begin
    Struct.new("Test", :a)
    a = Struct::Test.new("a")
    Struct.__send__(:remove_const,:Test)
    Struct.new("Test", :a, :b)
    assert_raise(TypeError) do
      a.__send__(:initialize_copy, Struct::Test.new("a", "b"))
    end
  ensure
    Struct.__send__(:remove_const,:Test)
  end
end
