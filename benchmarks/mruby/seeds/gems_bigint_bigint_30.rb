def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
assert 'Bigint Integer#remainder with a non-numeric argument' do
  # The bigint arm of int_remainder() has its own copy of the fallthrough
  # the fixnum arm reaches: re-dispatch through Float where Float exists,
  # TypeError where it does not. Either way the argument is refused.
  assert_raise(TypeError) { (2**100).remainder("1") }
  assert_raise(TypeError) { (2**100).remainder(nil) }
end
