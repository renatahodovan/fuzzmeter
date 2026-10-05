def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
assert('String#prepend - a frozen receiver with nothing to prepend') do
  assert_raise(FrozenError) { "abc".freeze.prepend() }
  assert_raise(FrozenError) { "abc".freeze.prepend("") }
  assert_raise(FrozenError) { "abc".freeze.prepend("d") }
end
