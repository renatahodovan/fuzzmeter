def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
assert('String#freeze') do
  str = "hello"
  str.freeze

  assert_raise(FrozenError) { str.upcase! }
end
