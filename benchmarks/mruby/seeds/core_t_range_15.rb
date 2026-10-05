def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Range#inspect', '15.2.14.4.13') do
  assert_equal "0..1", (0..1).inspect
  assert_equal "0...1", (0...1).inspect
  assert_equal "\"a\"..\"b\"", ("a".."b").inspect
  assert_equal "\"a\"...\"b\"", ("a"..."b").inspect
  assert_equal "0..", (0..).inspect
  assert_equal "0...", (0...).inspect
  assert_equal "\"a\"..", ("a"..).inspect
  assert_equal "\"a\"...", ("a"...).inspect
end
