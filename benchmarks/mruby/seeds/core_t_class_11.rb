def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
assert('Class 7') do
  class C7_A; end
  class C7_B; end

  class C7 < C7_A; end

  assert_raise(TypeError) do
    # Different superclass.
    class C7 < C7_B; end
  end
end
