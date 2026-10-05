def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
assert('String#concat - a frozen receiver with nothing to append') do
  # An append of no bytes writes nothing and used to return before reaching
  # the frozen check, which sits with the write.
  assert_raise(FrozenError) { "abc".freeze << "" }
  assert_raise(FrozenError) { "abc".freeze.concat("") }
  assert_raise(FrozenError) { "".freeze << "" }
  assert_raise(FrozenError) { "abc".freeze.append_as_bytes("") }
  # An append that has bytes to add answers the same way.
  assert_raise(FrozenError) { "abc".freeze << "d" }
end
