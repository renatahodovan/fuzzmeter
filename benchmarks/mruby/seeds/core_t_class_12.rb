def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
assert('Class 8') do
  class C8_A; end

  class C8; end  # superclass is Object

  assert_raise(TypeError) do
    # Different superclass.
    class C8 < C8_A; end
  end
end
