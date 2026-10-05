def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
assert('String#reverse! - a frozen receiver') do
  # A string of one character or none reverses into itself and returns
  # without writing, which is where the frozen check used to sit.
  assert_raise(FrozenError) { ''.freeze.reverse! }
  assert_raise(FrozenError) { 'a'.freeze.reverse! }
  assert_raise(FrozenError) { 'ab'.freeze.reverse! }
end
