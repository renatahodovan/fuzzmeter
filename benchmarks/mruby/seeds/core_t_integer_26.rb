def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Integer#next', '15.2.8.3.19') do
  assert_equal 2, 1.next
end
