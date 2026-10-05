def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
assert('Class 9') do
  Class9Const = "a"

  assert_raise(TypeError) do
    class Class9Const; end
  end
end
