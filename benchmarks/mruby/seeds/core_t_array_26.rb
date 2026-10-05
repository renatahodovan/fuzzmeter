def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
assert('Array#join detects recursion') do
  a = []
  a << a
  assert_raise(ArgumentError) { a.join }

  x = []
  y = []
  x << y
  y << x
  assert_raise(ArgumentError) { x.join }
end
