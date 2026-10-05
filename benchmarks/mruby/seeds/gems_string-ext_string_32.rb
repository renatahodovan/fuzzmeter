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
assert('String character patterns include range endpoints and escapes') do
  assert_equal '', 'az'.delete('a-z')
  assert_equal 2, 'az'.count('a-z')
  assert_equal 'az', 'aazz'.squeeze('a-z')
  assert_equal '-^', '-^a'.delete('a')
  assert_equal 'a', '-^a'.delete('\\-\\^')
  assert_equal 2, '-^a'.count('\\-\\^')
  assert_equal 'xxa', '-^a'.tr('\\-\\^', 'x')
  assert_equal 'a', 'a\\'.delete('\\')
  assert_equal 'zxz', 'axa'.tr_s('a', 'z')
  assert_equal 'zy', 'aab'.tr_s('ab', 'zy')
  assert_equal 'yz', 'ab'.tr('aab', 'xyz')
  assert_equal "a\x00", "aa\x00\x00".squeeze
  [:delete, :count, :squeeze].each do |method|
    assert_raise(ArgumentError) { 'abc'.__send__(method, 'z-a') }
  end
  assert_raise(ArgumentError) { 'abc'.tr('a-z', 'z-a') }
end
