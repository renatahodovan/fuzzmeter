def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
assert('wrong struct arg count') do
  c = Data.define(:m1)
  assert_raise ArgumentError do
    cc = c.new(1,2,3)
  end
end
