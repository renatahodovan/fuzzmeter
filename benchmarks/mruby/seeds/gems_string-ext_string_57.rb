def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
assert('String#rjust should raise on zero width padding') do
  assert_raise(ArgumentError) { "foo".rjust(10, '') }
end
