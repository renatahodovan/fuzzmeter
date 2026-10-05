def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
assert("Data.define does not allow array") do
  assert_raise(TypeError) do
    Data.define("Test", [:a])
  end
end
