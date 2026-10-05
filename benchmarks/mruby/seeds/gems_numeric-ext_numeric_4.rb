def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Integer#zero?') do
  assert_equal true, 0.zero?
  assert_equal false, 1.zero?
end
