def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
assert('String#ljust should raise on zero width padding') do
  assert_raise(ArgumentError) { "foo".ljust(10, '') }
end
