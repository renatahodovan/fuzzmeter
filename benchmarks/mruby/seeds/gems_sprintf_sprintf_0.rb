def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
assert('sprintf invalid') do
  assert_raise(ArgumentError) { sprintf('%1$*d', 3) }
  assert_raise(ArgumentError) { sprintf('%1$.*d', 3) }
end
