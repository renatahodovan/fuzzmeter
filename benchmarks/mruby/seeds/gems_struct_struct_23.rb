def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
assert("Struct.new does not allow array") do
  assert_raise(TypeError) do
    Struct.new("Test", [:a])
  end
end
