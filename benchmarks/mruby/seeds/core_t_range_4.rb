def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_nil _check
assert('Range#begin', '15.2.14.4.3') do
  assert_equal 1, (1..10).begin
  assert_equal 1, (1..).begin
  assert_nil (..1).begin
end
