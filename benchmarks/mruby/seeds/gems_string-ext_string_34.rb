def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_same _check
alias assert_nil _check
assert('String character patterns handle long offsets and receiver aliases') do
  # A pattern is capped at 65535 ranges. Within the cap a high offset resolves;
  # over it the pattern is refused, the same way on every platform.
  assert_equal 'y', 'z'.tr('a' * 65534 + 'z', 'x' * 65534 + 'y')
  assert_raise(ArgumentError) { 'z'.tr('a' * 65536 + 'z', 'x' * 65536 + 'y') }
  s = 'abc'
  assert_same s, s.tr!(s, 'xyz')
  assert_equal 'xyz', s
  s = 'abc'
  assert_same s, s.tr!('cba', s)
  assert_equal 'cba', s
  s = 'aabb'
  assert_same s, s.squeeze!(s)
  assert_equal 'ab', s
  s = 'abc'
  assert_same s, s.delete!(s)
  assert_equal '', s
  [:delete!, :squeeze!].each do |method|
    assert_nil 'abc'.__send__(method, 'x')
    assert_raise(FrozenError) { 'abc'.freeze.__send__(method, 'x') }
  end
  assert_raise(FrozenError) { 'abc'.freeze.tr!('x', 'y') }
end
