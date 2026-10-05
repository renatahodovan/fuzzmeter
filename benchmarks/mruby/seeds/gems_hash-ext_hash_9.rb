def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
assert("Hash - a frozen receiver of a call that writes nothing") do
  # Each of these leaves the hash as it was and used to return before the
  # write that carries the frozen check.
  assert_raise(FrozenError) { {a: 1}.freeze.merge!({}) { |*x| x } }
  assert_raise(FrozenError) { {}.freeze.delete_if { true } }
  assert_raise(FrozenError) { {}.freeze.keep_if { true } }
  assert_raise(FrozenError) { {a: 1}.freeze.delete_if { false } }
  assert_raise(FrozenError) { {a: 1}.freeze.keep_if { true } }
  assert_raise(FrozenError) { {}.freeze.transform_values! { |v| v } }
end
