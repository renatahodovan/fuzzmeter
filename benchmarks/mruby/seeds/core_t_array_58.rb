def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
assert('Array#freeze') do
  a = [].freeze
  assert_raise(FrozenError) do
    a[0] = 1
  end
end
